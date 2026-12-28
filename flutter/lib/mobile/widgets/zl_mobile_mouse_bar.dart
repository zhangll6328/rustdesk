import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_hbb/common.dart';
import 'package:flutter_hbb/models/input_model.dart';
import 'package:flutter_hbb/models/model.dart';
import 'package:provider/provider.dart';

/// Thumb-friendly floating quick-control bar for mobile -> desktop sessions.
/// Solves the hardest mobile remote pain points: left/right/double click,
/// drag-lock, wheel scrolling, and unmistakable Mouse <-> Touch mode switching.
class ZlMobileMouseBar extends StatefulWidget {
  final FFI ffi;

  const ZlMobileMouseBar({super.key, required this.ffi});

  @override
  State<ZlMobileMouseBar> createState() => _ZlMobileMouseBarState();
}

class _ZlMobileMouseBarState extends State<ZlMobileMouseBar> {
  bool _expanded = true;
  bool _dragLocked = false;
  bool _showBarKeys = false;

  InputModel get _input => widget.ffi.inputModel;

  @override
  void dispose() {
    if (_dragLocked) {
      _input.tapUp(MouseButtons.left);
    }
    super.dispose();
  }

  Future<void> _leftClick() async {
    HapticFeedback.selectionClick();
    if (_dragLocked) {
      await _toggleDragLock();
      return;
    }
    await _input.tap(MouseButtons.left);
  }

  Future<void> _doubleClick() async {
    HapticFeedback.mediumImpact();
    if (_dragLocked) {
      await _toggleDragLock();
    }
    await _input.tap(MouseButtons.left);
    await Future<void>.delayed(const Duration(milliseconds: 65));
    await _input.tap(MouseButtons.left);
  }

  Future<void> _rightClick() async {
    HapticFeedback.selectionClick();
    await _input.tap(MouseButtons.right);
  }

  Future<void> _toggleDragLock() async {
    HapticFeedback.lightImpact();
    if (_dragLocked) {
      await _input.tapUp(MouseButtons.left);
      if (mounted) setState(() => _dragLocked = false);
      showToast('已松开拖拽');
    } else {
      await _input.tapDown(MouseButtons.left);
      if (mounted) setState(() => _dragLocked = true);
      showToast('拖拽已锁定：滑动屏幕拖动，再点松开');
    }
  }

  Future<void> _scroll(int delta) async {
    HapticFeedback.selectionClick();
    await _input.scroll(delta);
  }

  void _sendKey(String keyName) {
    HapticFeedback.selectionClick();
    _input.inputKey(keyName, press: true);
  }

  Future<void> _toggleTouchMode() async {
    HapticFeedback.selectionClick();
    widget.ffi.ffiModel.toggleTouchMode();
    final isTouch = widget.ffi.ffiModel.touchMode;
    try {
      await bind.mainSetLocalOption(
        key: 'touch-mode',
        value: isTouch ? 'Y' : 'N',
      );
    } catch (_) {}
    showToast(isTouch ? '已切换：直接触控' : '已切换：虚拟鼠标（推荐）');
  }

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider.value(
      value: widget.ffi.ffiModel,
      child: Consumer<FfiModel>(
        builder: (context, ffiModel, _) {
          if (ffiModel.isPeerAndroid || ffiModel.viewOnly) {
            return const SizedBox.shrink();
          }
          final bottomInset = MediaQuery.of(context).padding.bottom;
          final isTouch = ffiModel.touchMode;

          return Positioned(
            right: 10,
            bottom: 72 + bottomInset,
            child: SafeArea(
              top: false,
              left: false,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  if (_expanded && _showBarKeys)
                    Container(
                      margin: const EdgeInsets.only(bottom: 6),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 6, vertical: 4),
                      decoration: BoxDecoration(
                        color: const Color(0xD9121822),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                            color: Colors.white.withOpacity(0.16), width: 1),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          _KeyChip(label: 'Esc', onTap: () => _sendKey('Escape')),
                          _KeyChip(label: '↩', onTap: () => _sendKey('Return')),
                          _KeyChip(label: '⌫', onTap: () => _sendKey('BackSpace')),
                          _KeyChip(label: 'Tab', onTap: () => _sendKey('Tab')),
                        ],
                      ),
                    ),
                  if (!_expanded)
                    Material(
                      color: _dragLocked
                          ? const Color(0xE6D97706)
                          : const Color(0xCC121822),
                      borderRadius: BorderRadius.circular(999),
                      elevation: 6,
                      child: InkWell(
                        borderRadius: BorderRadius.circular(999),
                        onTap: () => setState(() => _expanded = true),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 12, vertical: 8),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(999),
                            border: Border.all(
                              color: Colors.white.withOpacity(0.22),
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                _dragLocked
                                    ? Icons.pan_tool_alt
                                    : (isTouch
                                        ? Icons.touch_app
                                        : Icons.mouse),
                                color: Colors.white,
                                size: 17,
                              ),
                              const SizedBox(width: 5),
                              Text(
                                _dragLocked
                                    ? '拖拽中'
                                    : (isTouch ? '触控' : '鼠标'),
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    )
                  else
                    Material(
                      color: const Color(0xD9121822),
                      borderRadius: BorderRadius.circular(18),
                      elevation: 8,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 6, vertical: 6),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(
                            color: Colors.white.withOpacity(0.18),
                            width: 1,
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            _ActionPill(
                              label: isTouch ? '触控' : '鼠标',
                              icon: isTouch ? Icons.touch_app : Icons.mouse,
                              active: !isTouch,
                              activeColor: const Color(0xFF0EA5E9),
                              onTap: _toggleTouchMode,
                            ),
                            _divider(),
                            _ActionPill(
                              label: '左键',
                              onTap: _leftClick,
                            ),
                            _ActionPill(
                              label: '双击',
                              onTap: _doubleClick,
                            ),
                            _ActionPill(
                              label: '右键',
                              onTap: _rightClick,
                            ),
                            _ActionPill(
                              label: _dragLocked ? '松开' : '拖拽',
                              active: _dragLocked,
                              activeColor: const Color(0xFFD97706),
                              onTap: _toggleDragLock,
                            ),
                            _divider(),
                            _IconAction(
                              icon: Icons.keyboard_arrow_up,
                              tooltip: '向上滚动',
                              onTap: () => _scroll(120),
                            ),
                            _IconAction(
                              icon: Icons.keyboard_arrow_down,
                              tooltip: '向下滚动',
                              onTap: () => _scroll(-120),
                            ),
                            _IconAction(
                              icon: Icons.keyboard_alt_outlined,
                              tooltip: '常用按键',
                              active: _showBarKeys,
                              onTap: () =>
                                  setState(() => _showBarKeys = !_showBarKeys),
                            ),
                            _IconAction(
                              icon: Icons.chevron_right,
                              tooltip: '收起',
                              onTap: () => setState(() => _expanded = false),
                            ),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _divider() => Container(
        width: 1,
        height: 22,
        margin: const EdgeInsets.symmetric(horizontal: 4),
        color: Colors.white.withOpacity(0.18),
      );
}

class _ActionPill extends StatelessWidget {
  final String label;
  final IconData? icon;
  final bool active;
  final Color activeColor;
  final VoidCallback onTap;

  const _ActionPill({
    required this.label,
    this.icon,
    this.active = false,
    this.activeColor = const Color(0xFF0EA5E9),
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 2),
      child: InkWell(
        borderRadius: BorderRadius.circular(11),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 8),
          decoration: BoxDecoration(
            color: active
                ? activeColor
                : Colors.white.withOpacity(0.10),
            borderRadius: BorderRadius.circular(11),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (icon != null) ...[
                Icon(icon, size: 15, color: Colors.white),
                const SizedBox(width: 3),
              ],
              Text(
                label,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _IconAction extends StatelessWidget {
  final IconData icon;
  final String tooltip;
  final bool active;
  final VoidCallback onTap;

  const _IconAction({
    required this.icon,
    required this.tooltip,
    this.active = false,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(10),
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 1.5),
        padding: const EdgeInsets.all(6),
        decoration: BoxDecoration(
          color: active
              ? const Color(0xFF0EA5E9)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(icon, size: 19, color: Colors.white),
      ),
    );
  }
}

class _KeyChip extends StatelessWidget {
  final String label;
  final VoidCallback onTap;

  const _KeyChip({required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 2),
      child: InkWell(
        borderRadius: BorderRadius.circular(9),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.12),
            borderRadius: BorderRadius.circular(9),
          ),
          child: Text(
            label,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 11.5,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ),
    );
  }
}
