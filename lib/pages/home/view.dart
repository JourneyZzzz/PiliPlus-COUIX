import 'package:PiliPlus/common/style.dart';
import 'package:PiliPlus/common/widgets/liquid_glass.dart';
import 'package:PiliPlus/common/widgets/scroll_header_inset.dart';
import 'package:PiliPlus/common/widgets/image/network_img_layer.dart';
import 'package:PiliPlus/common/widgets/scroll_physics.dart' show tabBarView;
import 'package:PiliPlus/pages/common/common_page.dart';
import 'package:PiliPlus/pages/home/controller.dart';
import 'package:PiliPlus/pages/main/controller.dart';
import 'package:PiliPlus/pages/mine/controller.dart';
import 'package:PiliPlus/utils/extension/get_ext.dart';
import 'package:PiliPlus/utils/feed_back.dart';
import 'package:get/get.dart';
import 'package:material_design_icons_flutter/material_design_icons_flutter.dart';
import 'package:material_ui/material_ui.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends CommonPageState<HomePage>
    with AutomaticKeepAliveClientMixin {
  late ColorScheme _colorScheme;
  final _homeController = Get.putOrFind(HomeController.new);
  final _mainController = Get.find<MainController>();

  @override
  bool get needsCorrection => _homeController.hideTopBar;

  @override
  bool get wantKeepAlive => true;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _colorScheme = ColorScheme.of(context);
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final dark = _colorScheme.brightness == Brightness.dark;
    Widget tabBar;
    if (_homeController.tabs.length > 1) {
      tabBar = Padding(
        padding: const EdgeInsets.only(top: 4),
        child: SizedBox(
          height: 42,
          width: double.infinity,
          child: TabBar(
            controller: _homeController.tabController,
            tabs: _homeController.tabs.map((e) => Tab(text: e.label)).toList(),
            isScrollable: true,
            dividerColor: Colors.transparent,
            dividerHeight: 0,
            indicatorSize: TabBarIndicatorSize.tab,
            indicatorPadding: const EdgeInsets.symmetric(vertical: 5),
            labelPadding: const EdgeInsets.symmetric(horizontal: 14),
            labelColor: _colorScheme.primary,
            unselectedLabelColor: _colorScheme.onSurfaceVariant,
            labelStyle: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w600,
            ),
            unselectedLabelStyle: const TextStyle(
              fontSize: 14.5,
              fontWeight: FontWeight.w400,
            ),
            indicator: BoxDecoration(
              color: dark
                  ? Colors.white.withValues(alpha: .14)
                  : Colors.white.withValues(alpha: .86),
              borderRadius: const BorderRadius.all(Radius.circular(18)),
              border: Border.all(
                color: Colors.white.withValues(alpha: dark ? .18 : .90),
                width: .7,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: dark ? .20 : .05),
                  blurRadius: 8,
                  spreadRadius: -2,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            splashBorderRadius: const BorderRadius.all(Radius.circular(18)),
            tabAlignment: TabAlignment.center,
            onTap: (_) {
              feedBack();
              if (!_homeController.tabController.indexIsChanging) {
                _homeController.animateToTop();
              }
            },
          ),
        ),
      );
    } else {
      tabBar = const SizedBox(height: 6);
    }
    final body = onBuild(tabBarView(
      controller: _homeController.tabController,
      children: _homeController.tabs.map((e) => e.page).toList(),
    ));
    final hasToolbar = !_mainController.useSideBar && MediaQuery.isPortraitOf(context);
    final toolbar = hasToolbar ? customAppBar() : null;
    final staticInsetHeight =
        (hasToolbar ? Style.topBarHeight : 0.0) +
        (_homeController.tabs.length > 1 ? 46.0 : 6.0);

    Widget buildHeader(double toolbarHeight) {
      final factor = (toolbarHeight / Style.topBarHeight).clamp(0.0, 1.0);
      return RepaintBoundary(
        child: LiquidGlass(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (toolbar != null)
                ClipRect(
                  child: Align(
                    alignment: Alignment.bottomCenter,
                    heightFactor: factor,
                    child: Opacity(
                      opacity: factor,
                      child: Transform.scale(
                        scale: 0.96 + 0.04 * factor,
                        alignment: Alignment.bottomCenter,
                        child: toolbar,
                      ),
                    ),
                  ),
                ),
              tabBar,
            ],
          ),
        ),
      );
    }

    Widget header;
    if (!hasToolbar) {
      header = buildHeader(0);
    } else if (_homeController.hideTopBar) {
      if (_mainController.barOffset case final offset?) {
        header = Obx(() => buildHeader(Style.topBarHeight - offset.value));
      } else if (_homeController.showTopBar case final visible?) {
        header = Obx(() => TweenAnimationBuilder<double>(
          tween: Tween(end: visible.value ? Style.topBarHeight : 0.0),
          duration: const Duration(milliseconds: 500),
          curve: Curves.easeInOutCubicEmphasized,
          builder: (context, height, _) => buildHeader(height),
        ));
      } else {
        header = buildHeader(Style.topBarHeight);
      }
    } else {
      header = buildHeader(Style.topBarHeight);
    }

    return Stack(
      fit: StackFit.expand,
      children: [
        ScrollHeaderInset(height: staticInsetHeight, child: body),
        Positioned(
          top: 0,
          left: 0,
          right: 0,
          child: header,
        ),
      ],
    );
  }

  Widget customAppBar() {
    const padding = EdgeInsets.fromLTRB(14, 6, 14, 0);
    final dark = _colorScheme.brightness == Brightness.dark;
    final glassFill = dark
        ? const Color(0xFF1F2026).withValues(alpha: .68)
        : Colors.white.withValues(alpha: .74);
    final glassBorder = Colors.white.withValues(alpha: dark ? .14 : .86);
    final child = Row(
      children: [
        searchBar(glassFill, glassBorder),
        const SizedBox(width: 6),
        msgBadge(
          _mainController,
          toolbarColor: glassFill,
          borderColor: glassBorder,
        ),
        Obx(() => IconButton(
          tooltip: '我的',
          onPressed: _mainController.toMinePage,
          style: _toolbarStyle(glassFill, glassBorder),
          icon: Icon(_mainController.accountService.isLogin.value && MineController.anonymity.value
              ? MdiIcons.incognito
              : Icons.person_outline_rounded),
        )),
      ],
    );
    return Container(
      height: Style.topBarHeight,
      padding: padding,
      child: child,
    );
  }

  Widget searchBar(Color glassFill, Color glassBorder) {
    const borderRadius = BorderRadius.all(Radius.circular(25));
    return Expanded(
      child: SizedBox(
        height: 44,
        child: Material(
          shape: RoundedRectangleBorder(
            borderRadius: borderRadius,
            side: BorderSide(color: glassBorder, width: .8),
          ),
          color: glassFill,
          child: InkWell(
            borderRadius: borderRadius,
            splashColor: _colorScheme.primaryContainer.withValues(
              alpha: 0.3,
            ),
            onTap: () => Get.toNamed(
              '/search',
              parameters: _homeController.enableSearchWord
                  ? {'hintText': _homeController.defaultSearch.value}
                  : null,
            ),
            child: Row(
              children: [
                const SizedBox(width: 14),
                Icon(
                  Icons.search_outlined,
                  color: _colorScheme.onSecondaryContainer,
                  semanticLabel: '搜索',
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Obx(
                    () => Text(
                      _homeController.defaultSearch.value,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(color: _colorScheme.outline),
                    ),
                  ),
                ),
                const SizedBox(width: 5),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

Widget userAvatar({
  required ColorScheme colorScheme,
  required MainController mainController,
}) {
  return Semantics(
    label: "我的",
    child: Obx(
      () {
        if (mainController.accountService.isLogin.value) {
          return Stack(
            clipBehavior: .none,
            children: [
              NetworkImgLayer(
                type: .avatar,
                width: 34,
                height: 34,
                src: mainController.accountService.face.value,
              ),
              Positioned.fill(
                child: Material(
                  type: .transparency,
                  child: InkWell(
                    onTap: mainController.toMinePage,
                    splashColor: colorScheme.primaryContainer.withValues(
                      alpha: 0.3,
                    ),
                    customBorder: const CircleBorder(),
                  ),
                ),
              ),
              Positioned(
                right: -4,
                bottom: -4,
                child: Obx(
                  () => MineController.anonymity.value
                      ? IgnorePointer(
                          child: Container(
                            padding: const .all(2),
                            decoration: BoxDecoration(
                              shape: .circle,
                              color: colorScheme.secondaryContainer,
                            ),
                            child: Icon(
                              size: 14,
                              MdiIcons.incognito,
                              color: colorScheme.onSecondaryContainer,
                            ),
                          ),
                        )
                      : const SizedBox.shrink(),
                ),
              ),
            ],
          );
        }
        return SizedBox(
          width: 38,
          height: 38,
          child: IconButton(
            tooltip: '点击登录',
            style: IconButton.styleFrom(
              padding: .zero,
              backgroundColor: colorScheme.onInverseSurface,
            ),
            onPressed: mainController.toMinePage,
            icon: Icon(
              Icons.person_rounded,
              size: 22,
              color: colorScheme.primary,
            ),
          ),
        );
      },
    ),
  );
}

ButtonStyle _toolbarStyle(Color surface, [Color? borderColor]) =>
    IconButton.styleFrom(
      backgroundColor: surface,
      fixedSize: const Size.square(40),
      iconSize: 22,
      padding: EdgeInsets.zero,
      shape: CircleBorder(
        side: borderColor == null
            ? BorderSide.none
            : BorderSide(color: borderColor, width: .8),
      ),
    );

Widget msgBadge(
  MainController mainController, {
  Color? toolbarColor,
  Color? borderColor,
}) {
  return Obx(() {
    final loggedIn = mainController.accountService.isLogin.value;
    final count = mainController.msgUnReadCount.value;
    final isNumBadge = mainController.msgBadgeMode == .number;
    return IconButton(
      tooltip: '消息',
      style: toolbarColor == null
          ? null
          : _toolbarStyle(toolbarColor, borderColor),
      onPressed: () {
        if (!loggedIn) {
          Get.toNamed('/loginPage');
          return;
        }
        mainController
          ..clearUnreadMsg()
          ..lastCheckUnreadAt = DateTime.now().millisecondsSinceEpoch;
        Get.toNamed('/whisper');
      },
      icon: Badge(
        isLabelVisible: loggedIn && mainController.msgBadgeMode != .hidden && count != null,
        alignment: isNumBadge
            ? const Alignment(0.0, -0.85)
            : const Alignment(1.0, -0.85),
        label: isNumBadge && count != null ? Text(count) : null,
        child: const Icon(Icons.chat_bubble_outline_rounded),
      ),
    );
  });
}
