import 'package:PiliPlus/common/widgets/scroll_header_inset.dart';
import 'package:PiliPlus/common/skeleton/video_card_v.dart';
import 'package:PiliPlus/common/sliver_single_child_delegate.dart';
import 'package:PiliPlus/common/style.dart';
import 'package:PiliPlus/common/widgets/flutter/refresh_indicator.dart';
import 'package:PiliPlus/common/widgets/loading_widget/http_error.dart';
import 'package:PiliPlus/common/widgets/scaffold/simple_scaffold.dart';
import 'package:PiliPlus/common/widgets/video_card/video_card_v.dart';
import 'package:PiliPlus/http/loading_state.dart';
import 'package:PiliPlus/pages/rcmd/controller.dart';
import 'package:PiliPlus/utils/grid.dart';
import 'package:PiliPlus/utils/platform_utils.dart';
import 'package:PiliPlus/utils/storage_pref.dart';
import 'package:flutter_staggered_grid_view/flutter_staggered_grid_view.dart';
import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart';

class RcmdPage extends StatefulWidget {
  const RcmdPage({super.key});

  @override
  State<RcmdPage> createState() => _RcmdPageState();
}

class _RcmdPageState extends State<RcmdPage>
    with AutomaticKeepAliveClientMixin {
  final controller = Get.put(RcmdController());

  @override
  bool get wantKeepAlive => true;

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final colorScheme = ColorScheme.of(context);
    final isWideScreen = MediaQuery.sizeOf(context).width >= 600;
    final child = Padding(
      padding: const .symmetric(horizontal: Style.safeSpace),
      child: refreshIndicator(
        key: controller.refreshKey,
        onRefresh: controller.onRefresh,
        child: CustomScrollView(
          controller: controller.scrollController,
          physics: const AlwaysScrollableScrollPhysics(),
          cacheExtent: isWideScreen ? 200 : null,
          slivers: [
            SliverToBoxAdapter(child: SizedBox(height: ScrollHeaderInset.of(context))),
            SliverPadding(
              padding: const .only(top: Style.cardSpace, bottom: 100),
              sliver: Obx(
                () => _buildBody(
                  colorScheme,
                  controller.loadingState.value,
                  isWideScreen: isWideScreen,
                ),
              ),
            ),
          ],
        ),
      ),
    );
    if (PlatformUtils.isDesktop && Pref.showRefreshFAB) {
      return ScaffoldLayout(
        body: child,
        fab: Padding(
          padding: const .only(
            right: kFloatingActionButtonMargin,
            bottom: 80 + kFloatingActionButtonMargin,
          ),
          child: FloatingActionButton(
            tooltip: '刷新',
            onPressed: controller.toTopAndRefresh,
            backgroundColor: colorScheme.secondaryContainer,
            foregroundColor: colorScheme.onSecondaryContainer,
            child: const Icon(Icons.refresh),
          ),
        ),
      );
    }
    return child;
  }

  late final gridDelegate = SliverGridDelegateWithExtentAndRatio(
    mainAxisSpacing: Style.cardSpace,
    crossAxisSpacing: Style.cardSpace,
    maxCrossAxisExtent: Pref.recommendCardWidth,
    childAspectRatio: Style.aspectRatio,
    mainAxisExtent: MediaQuery.textScalerOf(context).scale(90),
  );

  Widget _buildBody(
    ColorScheme colorScheme,
    LoadingState<List<dynamic>?> loadingState, {
    required bool isWideScreen,
  }) {
    return switch (loadingState) {
      Loading() => _buildSkeleton,
      Success(:final response) =>
        response != null && response.isNotEmpty
            ? _recommendations(response, colorScheme, isWideScreen: isWideScreen)
            : HttpError(onReload: controller.onReload),
      Error(:final errMsg) => HttpError(
        errMsg: errMsg,
        onReload: controller.onReload,
      ),
    };
  }

  Widget _recommendations(
    List<dynamic> items,
    ColorScheme colors, {
    required bool isWideScreen,
  }) {
    final marker = controller.lastRefreshAt;
    final count = items.length + (marker == null ? 0 : 1);
    Widget buildItem(BuildContext context, int index) {
      if (index == count - 1) controller.onLoadMore();
      if (index == marker) {
        return Card(
          child: InkWell(
            onTap: () => controller
              ..animateToTop()
              ..onRefresh(),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: 10,
                vertical: 20,
              ),
              child: Text(
                '上次看到这里\n点击刷新',
                textAlign: TextAlign.center,
                style: TextStyle(color: colors.onSurfaceVariant),
              ),
            ),
          ),
        );
      }
      final item =
          items[marker != null && index > marker ? index - 1 : index];
      return VideoCardV(
        videoItem: item,
        onRemove: () {
          final current = controller.loadingState.value.dataOrNull;
          if (current == null) return;
          final i = current.indexOf(item);
          if (i < 0) return;
          final boundary = controller.lastRefreshAt;
          if (boundary != null && i < boundary) {
            controller.lastRefreshAt = boundary - 1;
          }
          current.removeAt(i);
          controller.loadingState.refresh();
        },
      );
    }

    if (isWideScreen) {
      return SliverGrid.builder(
        gridDelegate: gridDelegate,
        itemCount: count,
        itemBuilder: buildItem,
      );
    }
    return SliverMasonryGrid.extent(
      maxCrossAxisExtent: Pref.recommendCardWidth,
      crossAxisSpacing: Style.cardSpace,
      mainAxisSpacing: Style.cardSpace,
      childCount: count,
      itemBuilder: buildItem,
    );
  }

  Widget get _buildSkeleton => SliverGrid(
    gridDelegate: gridDelegate,
    delegate: const SliverSingleChildDelegate(
      count: 10,
      child: VideoCardVSkeleton(),
    ),
  );
}
