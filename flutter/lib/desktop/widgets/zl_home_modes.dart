import 'dart:io';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_hbb/common.dart';
import 'package:flutter_hbb/common/zl_theme.dart';
import 'package:flutter_hbb/desktop/pages/desktop_setting_page.dart';
import 'package:flutter_hbb/models/peer_model.dart';
import 'package:flutter_hbb/models/server_model.dart';
import 'package:provider/provider.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:url_launcher/url_launcher.dart';

/// Shared entry point that renders the active creative desktop layout mode.
/// All three modes are true structural layouts sharing live RustDesk/ZLDesk state.
class ZlCreativeHomeShell extends StatefulWidget {
  final ZlLayoutMode mode;
  final bool svcStopped;
  final bool canScreenRecording;
  final bool isProcessTrust;
  final VoidCallback onOpenPassword;
  final VoidCallback onToggleSvc;

  const ZlCreativeHomeShell({
    Key? key,
    required this.mode,
    required this.svcStopped,
    required this.canScreenRecording,
    required this.isProcessTrust,
    required this.onOpenPassword,
    required this.onToggleSvc,
  }) : super(key: key);

  @override
  State<ZlCreativeHomeShell> createState() => _ZlCreativeHomeShellState();
}

class _ZlCreativeHomeShellState extends State<ZlCreativeHomeShell> {
  final TextEditingController _idCtrl = TextEditingController();
  bool _showPassword = false;

  @override
  void dispose() {
    _idCtrl.dispose();
    super.dispose();
  }

  void _copyId(String id) {
    final clean = id.replaceAll(' ', '');
    if (clean.isEmpty || clean == '-') return;
    Clipboard.setData(ClipboardData(text: clean));
    showToast('已复制本机 ID');
  }

  void _connectTo(String rawId, {bool fileTransfer = false}) {
    final id = rawId.trim().replaceAll(' ', '');
    if (id.isEmpty) {
      showToast('请输入对方 ID');
      return;
    }
    connect(context, id, isFileTransfer: fileTransfer);
  }

  void _openSettings() {
    if (DesktopSettingPage.tabKeys.isNotEmpty) {
      DesktopSettingPage.switch2page(DesktopSettingPage.tabKeys[0]);
    }
  }

  void _showQr(String id) {
    final clean = id.replaceAll(' ', '');
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('扫码连接本机'),
        content: SizedBox(
          width: 240,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: QrImageView(
                  data: clean.isEmpty ? 'zldesk' : clean,
                  size: 196,
                  backgroundColor: Colors.white,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                _formatId(clean),
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1.4,
                  fontFamily: 'monospace',
                ),
              ),
              const SizedBox(height: 4),
              const Text(
                '手机端 ZLDesk 输入或扫描此 ID 即可发起连接',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 12, color: Colors.black54),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () {
              _copyId(clean);
              Navigator.of(ctx).pop();
            },
            child: const Text('复制 ID'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('关闭'),
          ),
        ],
      ),
    );
  }

  Future<void> _openDoctor() async {
    await showZlDoctorDialog(
      context: context,
      mode: widget.mode,
      svcStopped: widget.svcStopped,
      connectStatus: gFFI.serverModel.connectStatus,
      canScreenRecording: widget.canScreenRecording,
      isProcessTrust: widget.isProcessTrust,
      onToggleSvc: widget.onToggleSvc,
    );
  }

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: gFFI.serverModel),
        ChangeNotifierProvider.value(value: gFFI.recentPeersModel),
      ],
      child: Consumer2<ServerModel, Peers>(
        builder: (context, server, recent, _) {
          final idRaw = server.serverId.text.trim();
          final idDisplay = _formatId(idRaw);
          final online = server.connectStatus == 1 && !widget.svcStopped;
          final allowControl = !widget.svcStopped;
          final passwd = server.serverPasswd.text;
          final peers = recent.peers;
          final shared = _ZlHomeProps(
            idDisplay: idDisplay,
            idRaw: idRaw,
            password: passwd,
            showPassword: _showPassword,
            online: online,
            svcStopped: widget.svcStopped,
            allowControl: allowControl,
            peers: peers,
            idController: _idCtrl,
            onCopyId: () => _copyId(idRaw),
            onToggleShowPassword: () =>
                setState(() => _showPassword = !_showPassword),
            onChangePassword: widget.onOpenPassword,
            onShowQr: () => _showQr(idRaw),
            onToggleAllowControl: widget.onToggleSvc,
            onConnect: (id, {fileTransfer = false}) =>
                _connectTo(id, fileTransfer: fileTransfer),
            onOpenDoctor: _openDoctor,
            onOpenSettings: _openSettings,
          );
          switch (widget.mode) {
            case ZlLayoutMode.spatial:
              return _SpatialCanvasHome(p: shared);
            case ZlLayoutMode.neopop:
              return _NeoPopZineHome(p: shared);
            case ZlLayoutMode.hardware:
            case ZlLayoutMode.classic:
              return _HardwareDeckHome(p: shared);
          }
        },
      ),
    );
  }
}

class _ZlHomeProps {
  final String idDisplay;
  final String idRaw;
  final String password;
  final bool showPassword;
  final bool online;
  final bool svcStopped;
  final bool allowControl;
  final List<Peer> peers;
  final TextEditingController idController;
  final VoidCallback onCopyId;
  final VoidCallback onToggleShowPassword;
  final VoidCallback onChangePassword;
  final VoidCallback onShowQr;
  final VoidCallback onToggleAllowControl;
  final void Function(String id, {bool fileTransfer}) onConnect;
  final VoidCallback onOpenDoctor;
  final VoidCallback onOpenSettings;

  const _ZlHomeProps({
    required this.idDisplay,
    required this.idRaw,
    required this.password,
    required this.showPassword,
    required this.online,
    required this.svcStopped,
    required this.allowControl,
    required this.peers,
    required this.idController,
    required this.onCopyId,
    required this.onToggleShowPassword,
    required this.onChangePassword,
    required this.onShowQr,
    required this.onToggleAllowControl,
    required this.onConnect,
    required this.onOpenDoctor,
    required this.onOpenSettings,
  });
}

String _formatId(String raw) {
  final c = raw.replaceAll(' ', '');
  if (c.isEmpty) return '--- --- ---';
  if (c.length <= 3) return c;
  final buf = StringBuffer();
  for (int i = 0; i < c.length; i++) {
    if (i > 0 && (c.length - i) % 3 == 0) buf.write(' ');
    buf.write(c[i]);
  }
  return buf.toString();
}

String _peerTitle(Peer peer) {
  if (peer.alias.trim().isNotEmpty) return peer.alias.trim();
  if (peer.hostname.trim().isNotEmpty) return peer.hostname.trim();
  return _formatId(peer.id);
}

IconData _peerIcon(Peer peer) {
  final p = peer.platform.toLowerCase();
  if (p.contains('android') || p.contains('ios')) return Icons.smartphone;
  if (p.contains('mac')) return Icons.laptop_mac;
  if (p.contains('win')) return Icons.desktop_windows;
  if (p.contains('linux')) return Icons.computer;
  return Icons.devices;
}

/// Compact 3-mode (+ classic) instant layout switcher shown in every mode header.
class ZlModeSwitcher extends StatelessWidget {
  final bool dark;
  final bool neoPop;

  const ZlModeSwitcher({
    Key? key,
    this.dark = false,
    this.neoPop = false,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<ZlLayoutMode>(
      valueListenable: ZlLayoutState.currentMode,
      builder: (context, current, _) {
        final bg = neoPop
            ? const Color(0xFFFFFDF7)
            : (dark ? const Color(0xFF102033) : const Color(0xFFD5D1C8));
        final border = neoPop
            ? const Color(0xFF141414)
            : (dark ? const Color(0xFF28486B) : const Color(0xFFB3AEA3));
        return Container(
          padding: const EdgeInsets.all(3),
          decoration: BoxDecoration(
            color: bg,
            borderRadius: BorderRadius.circular(neoPop ? 10 : 999),
            border: Border.all(color: border, width: neoPop ? 2 : 1),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: ZlLayoutMode.values.map((m) {
              final active = m == current;
              final activeBg = neoPop
                  ? const Color(0xFFFFD84D)
                  : (dark
                      ? const Color(0xFF2CE3C6)
                      : const Color(0xFF1A1A1A));
              final activeFg = neoPop
                  ? const Color(0xFF141414)
                  : (dark ? const Color(0xFF06131D) : const Color(0xFFF6F4EF));
              final inactiveFg = neoPop
                  ? const Color(0xFF222222)
                  : (dark
                      ? const Color(0xFFA7BBD0)
                      : const Color(0xFF4A4741));
              return InkWell(
                onTap: () => ZlLayoutState.select(m),
                borderRadius: BorderRadius.circular(neoPop ? 7 : 999),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 160),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(
                    color: active ? activeBg : Colors.transparent,
                    borderRadius: BorderRadius.circular(neoPop ? 7 : 999),
                    border: active && neoPop
                        ? Border.all(color: const Color(0xFF141414), width: 1.5)
                        : null,
                  ),
                  child: Text(
                    m.label,
                    style: TextStyle(
                      fontSize: 11.5,
                      fontWeight: active ? FontWeight.w800 : FontWeight.w600,
                      color: active ? activeFg : inactiveFg,
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        );
      },
    );
  }
}

/// Lightning-rabbit brand badge shared across all 3 creative layouts.
Widget _rabbitBadge({double size = 34, double radius = 10, Color? border}) {
  return Container(
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(radius),
      border: border != null ? Border.all(color: border, width: 2) : null,
    ),
    child: ClipRRect(
      borderRadius: BorderRadius.circular(radius - (border != null ? 1.5 : 0)),
      child: Image.asset(
        'assets/zldesk_rabbit.png',
        width: size,
        height: size,
        fit: BoxFit.cover,
      ),
    ),
  );
}

// =============================================================================
// MODE A: 掌上硬件合成器 (Tactile Hardware Deck)
// =============================================================================
class _HardwareDeckHome extends StatelessWidget {
  final _ZlHomeProps p;
  const _HardwareDeckHome({required this.p});

  @override
  Widget build(BuildContext context) {
    const chassis = Color(0xFFE8E4DC);
    const panel = Color(0xFFF4F1EB);
    const oled = Color(0xFF11181C);
    const oledGlow = Color(0xFF4AF0C5);
    const accent = Color(0xFFEC5A29);
    const ink = Color(0xFF1C1B19);
    const muted = Color(0xFF635F57);
    const line = Color(0xFFC8C2B6);

    return Container(
      color: chassis,
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
          child: Column(
            children: [
              // Top rack bar
              Row(
                children: [
                  _rabbitBadge(size: 36, radius: 10, border: ink),
                  const SizedBox(width: 10),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: const [
                      Text(
                        'ZLDesk',
                        style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 0.4,
                          color: ink,
                        ),
                      ),
                      Text(
                        'DECK // 硬件控制台',
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 1.1,
                          fontFamily: 'monospace',
                          color: muted,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(width: 18),
                  const ZlModeSwitcher(),
                  const Spacer(),
                  _hwButton(
                    icon: Icons.build_circle_outlined,
                    label: '一键修复',
                    bg: const Color(0xFFF6E3C5),
                    fg: const Color(0xFF4A2B00),
                    border: const Color(0xFFC79B59),
                    onTap: p.onOpenDoctor,
                  ),
                  const SizedBox(width: 8),
                  _hwButton(
                    icon: Icons.tune,
                    label: '设置',
                    bg: panel,
                    fg: ink,
                    border: line,
                    onTap: p.onOpenSettings,
                  ),
                ],
              ),
              const SizedBox(height: 16),
              // Main two-module instrument surface
              Expanded(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Left: OLED Local Node module
                    SizedBox(
                      width: 340,
                      child: Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: panel,
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(color: line, width: 1.5),
                          boxShadow: const [
                            BoxShadow(
                              color: Color(0x18000000),
                              blurRadius: 12,
                              offset: Offset(0, 4),
                            ),
                          ],
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            // Status LED + rocker row
                            Row(
                              children: [
                                Container(
                                  width: 10,
                                  height: 10,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: p.online
                                        ? const Color(0xFF19B36B)
                                        : accent,
                                    boxShadow: [
                                      BoxShadow(
                                        color: (p.online
                                                ? const Color(0xFF19B36B)
                                                : accent)
                                            .withOpacity(0.55),
                                        blurRadius: 8,
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  p.online ? '本机在线 · 可被控' : '待机 / 服务暂停',
                                  style: const TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w700,
                                    color: ink,
                                  ),
                                ),
                                const Spacer(),
                                Switch(
                                  value: p.allowControl,
                                  activeColor: const Color(0xFF19B36B),
                                  onChanged: (_) => p.onToggleAllowControl(),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            // Recessed OLED display for Local ID
                            Container(
                              padding: const EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                color: oled,
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(
                                    color: const Color(0xFF28343B), width: 2),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: const [
                                      Text(
                                        'LOCAL ID // 本机识别码',
                                        style: TextStyle(
                                          fontSize: 10,
                                          fontWeight: FontWeight.w700,
                                          letterSpacing: 1.0,
                                          fontFamily: 'monospace',
                                          color: Color(0xFF7B939B),
                                        ),
                                      ),
                                      Spacer(),
                                      Text(
                                        'CLICK COPY',
                                        style: TextStyle(
                                          fontSize: 9,
                                          fontFamily: 'monospace',
                                          color: oledGlow,
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 10),
                                  InkWell(
                                    onTap: p.onCopyId,
                                    child: Text(
                                      p.idDisplay,
                                      style: const TextStyle(
                                        fontSize: 30,
                                        fontWeight: FontWeight.w800,
                                        letterSpacing: 1.8,
                                        fontFamily: 'monospace',
                                        color: oledGlow,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 12),
                                  Row(
                                    children: [
                                      Expanded(
                                        child: _oledKey(
                                          icon: Icons.copy,
                                          label: '复制 ID',
                                          onTap: p.onCopyId,
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      Expanded(
                                        child: _oledKey(
                                          icon: Icons.qr_code_2,
                                          label: '二维码',
                                          onTap: p.onShowQr,
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 14),
                            // Password strip
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 14, vertical: 12),
                              decoration: BoxDecoration(
                                color: chassis,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(color: line),
                              ),
                              child: Row(
                                children: [
                                  const Icon(Icons.key_rounded,
                                      size: 16, color: muted),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        const Text(
                                          '连接密码',
                                          style: TextStyle(
                                              fontSize: 10, color: muted),
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          p.showPassword
                                              ? (p.password.isEmpty
                                                  ? '未设置'
                                                  : p.password)
                                              : '••••••••',
                                          style: const TextStyle(
                                            fontSize: 14,
                                            fontWeight: FontWeight.w700,
                                            fontFamily: 'monospace',
                                            color: ink,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  IconButton(
                                    tooltip: p.showPassword ? '隐藏' : '显示',
                                    icon: Icon(
                                      p.showPassword
                                          ? Icons.visibility_off
                                          : Icons.visibility,
                                      size: 18,
                                      color: ink,
                                    ),
                                    onPressed: p.onToggleShowPassword,
                                  ),
                                  TextButton(
                                    onPressed: p.onChangePassword,
                                    child: const Text('换密码'),
                                  ),
                                ],
                              ),
                            ),
                            const Spacer(),
                            // Guarded panic button: release stuck Command key
                            InkWell(
                              onTap: p.onOpenDoctor,
                              borderRadius: BorderRadius.circular(12),
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 14, vertical: 12),
                                decoration: BoxDecoration(
                                  color: const Color(0xFF231F1A),
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(
                                      color: const Color(0xFFF3B33D),
                                      width: 1.5),
                                ),
                                child: Row(
                                  children: const [
                                    Icon(Icons.bolt_rounded,
                                        color: Color(0xFFF3B33D), size: 18),
                                    SizedBox(width: 8),
                                    Expanded(
                                      child: Text(
                                        '自检 / 一键释放卡键',
                                        style: TextStyle(
                                          fontSize: 12.5,
                                          fontWeight: FontWeight.w700,
                                          color: Color(0xFFFFE5AE),
                                        ),
                                      ),
                                    ),
                                    Icon(Icons.arrow_forward_ios,
                                        color: Color(0xFFF3B33D), size: 12),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: 16),
                    // Right: Quick Connect + Cartridge Device Slots
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          // Quick connect deck
                          Container(
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              color: panel,
                              borderRadius: BorderRadius.circular(18),
                              border: Border.all(color: line, width: 1.5),
                            ),
                            child: Row(
                              children: [
                                Expanded(
                                  child: TextField(
                                    controller: p.idController,
                                    onSubmitted: (v) => p.onConnect(v),
                                    style: const TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.w700,
                                      fontFamily: 'monospace',
                                      color: ink,
                                    ),
                                    decoration: InputDecoration(
                                      hintText: '输入对方 ID 或粘贴链接，回车直连…',
                                      hintStyle: const TextStyle(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w500,
                                        color: muted,
                                      ),
                                      filled: true,
                                      fillColor: chassis,
                                      contentPadding:
                                          const EdgeInsets.symmetric(
                                              horizontal: 14, vertical: 14),
                                      border: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(12),
                                        borderSide:
                                            const BorderSide(color: line),
                                      ),
                                      enabledBorder: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(12),
                                        borderSide:
                                            const BorderSide(color: line),
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                ElevatedButton.icon(
                                  onPressed: () =>
                                      p.onConnect(p.idController.text),
                                  icon: const Icon(Icons.arrow_forward_rounded,
                                      size: 18),
                                  label: const Text(
                                    '连接',
                                    style: TextStyle(
                                        fontSize: 15,
                                        fontWeight: FontWeight.w800),
                                  ),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: accent,
                                    foregroundColor: Colors.white,
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 24, vertical: 17),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    elevation: 0,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 14),
                          // Cartridge slot list
                          Expanded(
                            child: Container(
                              padding: const EdgeInsets.all(14),
                              decoration: BoxDecoration(
                                color: panel,
                                borderRadius: BorderRadius.circular(18),
                                border: Border.all(color: line, width: 1.5),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      const Text(
                                        'DEVICE CARTRIDGES // 常用设备槽',
                                        style: TextStyle(
                                          fontSize: 11,
                                          fontWeight: FontWeight.w800,
                                          letterSpacing: 1.0,
                                          fontFamily: 'monospace',
                                          color: muted,
                                        ),
                                      ),
                                      const Spacer(),
                                      Text(
                                        '${p.peers.length} 台',
                                        style: const TextStyle(
                                          fontSize: 11,
                                          fontWeight: FontWeight.w700,
                                          color: muted,
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 10),
                                  Expanded(
                                    child: p.peers.isEmpty
                                        ? const Center(
                                            child: Text(
                                              '暂无最近设备，在上方输入 ID 发起第一次连接',
                                              style: TextStyle(
                                                  color: muted, fontSize: 13),
                                            ),
                                          )
                                        : ListView.separated(
                                            itemCount: p.peers.length,
                                            separatorBuilder: (_, __) =>
                                                const SizedBox(height: 8),
                                            itemBuilder: (_, i) {
                                              final peer = p.peers[i];
                                              return Container(
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                        horizontal: 14,
                                                        vertical: 11),
                                                decoration: BoxDecoration(
                                                  color: chassis,
                                                  borderRadius:
                                                      BorderRadius.circular(12),
                                                  border: Border.all(
                                                    color: peer.online
                                                        ? const Color(
                                                            0xFF7CBBA0)
                                                        : line,
                                                  ),
                                                ),
                                                child: Row(
                                                  children: [
                                                    Container(
                                                      width: 8,
                                                      height: 8,
                                                      decoration: BoxDecoration(
                                                        shape: BoxShape.circle,
                                                        color: peer.online
                                                            ? const Color(
                                                                0xFF19B36B)
                                                            : const Color(
                                                                0xFF9B9589),
                                                      ),
                                                    ),
                                                    const SizedBox(width: 10),
                                                    Icon(_peerIcon(peer),
                                                        size: 20, color: ink),
                                                    const SizedBox(width: 10),
                                                    Expanded(
                                                      child: Column(
                                                        crossAxisAlignment:
                                                            CrossAxisAlignment
                                                                .start,
                                                        children: [
                                                          Text(
                                                            _peerTitle(peer),
                                                            maxLines: 1,
                                                            overflow:
                                                                TextOverflow
                                                                    .ellipsis,
                                                            style:
                                                                const TextStyle(
                                                              fontSize: 14,
                                                              fontWeight:
                                                                  FontWeight
                                                                      .w800,
                                                              color: ink,
                                                            ),
                                                          ),
                                                          Text(
                                                            '${_formatId(peer.id)} · ${peer.online ? "在线" : "离线"}',
                                                            style:
                                                                const TextStyle(
                                                              fontSize: 11,
                                                              fontFamily:
                                                                  'monospace',
                                                              color: muted,
                                                            ),
                                                          ),
                                                        ],
                                                      ),
                                                    ),
                                                    OutlinedButton(
                                                      onPressed: () =>
                                                          p.onConnect(
                                                        peer.id,
                                                        fileTransfer: true,
                                                      ),
                                                      style: OutlinedButton
                                                          .styleFrom(
                                                        foregroundColor: ink,
                                                        side: const BorderSide(
                                                            color: line),
                                                        padding:
                                                            const EdgeInsets
                                                                .symmetric(
                                                                horizontal: 10,
                                                                vertical: 8),
                                                      ),
                                                      child: const Text('传文件',
                                                          style: TextStyle(
                                                              fontSize: 12)),
                                                    ),
                                                    const SizedBox(width: 6),
                                                    ElevatedButton(
                                                      onPressed: () =>
                                                          p.onConnect(peer.id),
                                                      style: ElevatedButton
                                                          .styleFrom(
                                                        backgroundColor:
                                                            peer.online
                                                                ? ink
                                                                : const Color(
                                                                    0xFF8C867A),
                                                        foregroundColor:
                                                            Colors.white,
                                                        elevation: 0,
                                                        padding:
                                                            const EdgeInsets
                                                                .symmetric(
                                                                horizontal: 14,
                                                                vertical: 8),
                                                      ),
                                                      child: const Text('连接',
                                                          style: TextStyle(
                                                              fontSize: 12,
                                                              fontWeight:
                                                                  FontWeight
                                                                      .w700)),
                                                    ),
                                                  ],
                                                ),
                                              );
                                            },
                                          ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  static Widget _hwButton({
    required IconData icon,
    required String label,
    required Color bg,
    required Color fg,
    required Color border,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: border),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 15, color: fg),
            const SizedBox(width: 6),
            Text(
              label,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: fg,
              ),
            ),
          ],
        ),
      ),
    );
  }

  static Widget _oledKey({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 8),
        decoration: BoxDecoration(
          color: const Color(0xFF1D292F),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: const Color(0xFF334750)),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 14, color: const Color(0xFF4AF0C5)),
            const SizedBox(width: 5),
            Text(
              label,
              style: const TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w700,
                color: Color(0xFFD8F7EE),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// =============================================================================
// MODE B: 空间星图指挥台 (Live Spatial Topology Canvas)
// =============================================================================
class _SpatialCanvasHome extends StatelessWidget {
  final _ZlHomeProps p;
  const _SpatialCanvasHome({required this.p});

  @override
  Widget build(BuildContext context) {
    const cyan = Color(0xFF2CE3C6);
    const glass = Color(0xCC0D1B2E);
    const glassBorder = Color(0xFF274566);
    const fg = Color(0xFFEAF3FF);
    const muted = Color(0xFF91A8C3);

    return Container(
      decoration: const BoxDecoration(
        gradient: RadialGradient(
          center: Alignment(0, -0.08),
          radius: 0.95,
          colors: [Color(0xFF0E233A), Color(0xFF060E1B)],
        ),
      ),
      child: SafeArea(
        child: Column(
          children: [
            // Floating glass top bar
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 14, 20, 8),
              child: Row(
                children: [
                  _rabbitBadge(
                      size: 34, radius: 10, border: const Color(0xFF2CE3C6)),
                  const SizedBox(width: 10),
                  const Text(
                    'ZLDesk · 星图',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                      color: fg,
                    ),
                  ),
                  const SizedBox(width: 16),
                  const ZlModeSwitcher(dark: true),
                  const Spacer(),
                  _glassPill(
                    icon: Icons.build_circle_outlined,
                    label: '一键修复',
                    color: const Color(0xFFF6C453),
                    onTap: p.onOpenDoctor,
                  ),
                  const SizedBox(width: 8),
                  _glassPill(
                    icon: Icons.tune,
                    label: '设置',
                    color: fg,
                    onTap: p.onOpenSettings,
                  ),
                ],
              ),
            ),
            // Live spatial map area
            Expanded(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final w = constraints.maxWidth;
                  final h = constraints.maxHeight;
                  final center = Offset(w * 0.5, h * 0.5);
                  final shown = p.peers.take(6).toList();
                  final rx = math.min(w * 0.34, 340.0);
                  final ry = math.min(h * 0.33, 180.0);
                  final positions = List<Offset>.generate(shown.length, (i) {
                    final angle = -math.pi / 2 +
                        (2 * math.pi / math.max(shown.length, 1)) * i +
                        (shown.length == 2 ? math.pi / 2 : 0.25);
                    return Offset(
                      center.dx + math.cos(angle) * rx,
                      center.dy + math.sin(angle) * ry,
                    );
                  });

                  return Stack(
                    children: [
                      // Radar rings & beams
                      Positioned.fill(
                        child: CustomPaint(
                          painter: _StarMapPainter(
                            center: center,
                            targets: positions,
                            onlineFlags: shown.map((e) => e.online).toList(),
                          ),
                        ),
                      ),
                      // Center Hub: This Mac
                      Positioned(
                        left: center.dx - 118,
                        top: center.dy - 92,
                        width: 236,
                        child: Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: glass,
                            borderRadius: BorderRadius.circular(24),
                            border: Border.all(
                              color: p.online
                                  ? cyan.withOpacity(0.85)
                                  : const Color(0xFF475B72),
                              width: 1.8,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: (p.online ? cyan : Colors.blueGrey)
                                    .withOpacity(0.22),
                                blurRadius: 30,
                              ),
                            ],
                          ),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(
                                    Icons.circle,
                                    size: 8,
                                    color: p.online ? cyan : Colors.orange,
                                  ),
                                  const SizedBox(width: 6),
                                  Text(
                                    p.online ? '本机在线' : '服务暂停',
                                    style: const TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w700,
                                      color: cyan,
                                    ),
                                  ),
                                  const SizedBox(width: 6),
                                  InkWell(
                                    onTap: p.onToggleAllowControl,
                                    child: Text(
                                      p.allowControl ? '· 允许' : '· 关闭',
                                      style: const TextStyle(
                                          fontSize: 11, color: muted),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 8),
                              InkWell(
                                onTap: p.onCopyId,
                                child: Text(
                                  p.idDisplay,
                                  style: const TextStyle(
                                    fontSize: 22,
                                    fontWeight: FontWeight.w800,
                                    fontFamily: 'monospace',
                                    letterSpacing: 1.2,
                                    color: fg,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                p.showPassword
                                    ? (p.password.isEmpty
                                        ? '未设密码'
                                        : p.password)
                                    : '密码 ••••••',
                                style: const TextStyle(
                                    fontSize: 11.5, color: muted),
                              ),
                              const SizedBox(height: 10),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  _miniOrbAction(
                                      Icons.copy, '复制', p.onCopyId),
                                  const SizedBox(width: 6),
                                  _miniOrbAction(
                                      p.showPassword
                                          ? Icons.visibility_off
                                          : Icons.visibility,
                                      '密码',
                                      p.onToggleShowPassword),
                                  const SizedBox(width: 6),
                                  _miniOrbAction(
                                      Icons.qr_code_2, '扫码', p.onShowQr),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                      // Orbiting device islands
                      for (int i = 0; i < shown.length; i++)
                        Positioned(
                          left: (positions[i].dx - 102)
                              .clamp(16.0, math.max(16.0, w - 220)),
                          top: (positions[i].dy - 46)
                              .clamp(8.0, math.max(8.0, h - 104)),
                          width: 204,
                          child: Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: glass,
                              borderRadius: BorderRadius.circular(18),
                              border: Border.all(
                                color: shown[i].online
                                    ? cyan.withOpacity(0.55)
                                    : glassBorder,
                              ),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Row(
                                  children: [
                                    Icon(_peerIcon(shown[i]),
                                        size: 16,
                                        color:
                                            shown[i].online ? cyan : muted),
                                    const SizedBox(width: 6),
                                    Expanded(
                                      child: Text(
                                        _peerTitle(shown[i]),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                          fontSize: 13,
                                          fontWeight: FontWeight.w700,
                                          color: fg,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 3),
                                Text(
                                  '${_formatId(shown[i].id)} · ${shown[i].online ? "在线" : "离线"}',
                                  style: const TextStyle(
                                    fontSize: 10.5,
                                    fontFamily: 'monospace',
                                    color: muted,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Row(
                                  children: [
                                    Expanded(
                                      child: InkWell(
                                        onTap: () =>
                                            p.onConnect(shown[i].id),
                                        borderRadius:
                                            BorderRadius.circular(999),
                                        child: Container(
                                          padding: const EdgeInsets.symmetric(
                                              vertical: 5),
                                          alignment: Alignment.center,
                                          decoration: BoxDecoration(
                                            color: shown[i].online
                                                ? cyan
                                                : const Color(0xFF20364D),
                                            borderRadius:
                                                BorderRadius.circular(999),
                                          ),
                                          child: Text(
                                            '连接',
                                            style: TextStyle(
                                              fontSize: 11.5,
                                              fontWeight: FontWeight.w800,
                                              color: shown[i].online
                                                  ? const Color(0xFF04211D)
                                                  : fg,
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 6),
                                    InkWell(
                                      onTap: () => p.onConnect(shown[i].id,
                                          fileTransfer: true),
                                      borderRadius: BorderRadius.circular(999),
                                      child: Container(
                                        padding: const EdgeInsets.symmetric(
                                            horizontal: 9, vertical: 5),
                                        decoration: BoxDecoration(
                                          borderRadius:
                                              BorderRadius.circular(999),
                                          border:
                                              Border.all(color: glassBorder),
                                        ),
                                        child: const Text(
                                          '文件',
                                          style: TextStyle(
                                              fontSize: 11, color: muted),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ),
                      if (shown.isEmpty)
                        Positioned(
                          left: 0,
                          right: 0,
                          bottom: 28,
                          child: Center(
                            child: Text(
                              '在下方命令栏输入对方 ID，即可建立第一条星轨连线',
                              style: TextStyle(
                                color: muted.withOpacity(0.9),
                                fontSize: 13,
                              ),
                            ),
                          ),
                        ),
                    ],
                  );
                },
              ),
            ),
            // Floating bottom command dock
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 6, 24, 18),
              child: Center(
                child: Container(
                  constraints: const BoxConstraints(maxWidth: 720),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                  decoration: BoxDecoration(
                    color: glass,
                    borderRadius: BorderRadius.circular(999),
                    border: Border.all(color: glassBorder, width: 1.4),
                  ),
                  child: Row(
                    children: [
                      const SizedBox(width: 8),
                      const Icon(Icons.radar, color: cyan, size: 18),
                      const SizedBox(width: 10),
                      Expanded(
                        child: TextField(
                          controller: p.idController,
                          onSubmitted: (v) => p.onConnect(v),
                          style: const TextStyle(
                            color: fg,
                            fontFamily: 'monospace',
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                          ),
                          decoration: const InputDecoration(
                            isDense: true,
                            border: InputBorder.none,
                            hintText: '输入对方 ID 发起星轨连接…',
                            hintStyle: TextStyle(color: muted, fontSize: 13),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      ElevatedButton(
                        onPressed: () => p.onConnect(p.idController.text),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: cyan,
                          foregroundColor: const Color(0xFF04201B),
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(999),
                          ),
                          padding: const EdgeInsets.symmetric(
                              horizontal: 18, vertical: 12),
                        ),
                        child: const Text('发射连接 →',
                            style: TextStyle(fontWeight: FontWeight.w800)),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  static Widget _glassPill({
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(999),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
        decoration: BoxDecoration(
          color: const Color(0xAA102033),
          borderRadius: BorderRadius.circular(999),
          border: Border.all(color: const Color(0xFF28486B)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 14, color: color),
            const SizedBox(width: 5),
            Text(
              label,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }

  static Widget _miniOrbAction(
      IconData icon, String label, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(999),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(
          color: const Color(0xFF152941),
          borderRadius: BorderRadius.circular(999),
          border: Border.all(color: const Color(0xFF2B4D70)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 12, color: const Color(0xFF2CE3C6)),
            const SizedBox(width: 4),
            Text(
              label,
              style: const TextStyle(
                fontSize: 10.5,
                fontWeight: FontWeight.w700,
                color: Color(0xFFD8E8FF),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StarMapPainter extends CustomPainter {
  final Offset center;
  final List<Offset> targets;
  final List<bool> onlineFlags;

  const _StarMapPainter({
    required this.center,
    required this.targets,
    required this.onlineFlags,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final ringPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1
      ..color = const Color(0xFF244263).withOpacity(0.45);
    for (final r in [140.0, 230.0, 340.0]) {
      canvas.drawCircle(center, r, ringPaint);
    }
    for (int i = 0; i < targets.length; i++) {
      final t = targets[i];
      final online = onlineFlags[i];
      final beam = Paint()
        ..strokeWidth = online ? 2.0 : 1.2
        ..color = online
            ? const Color(0xFF2CE3C6).withOpacity(0.65)
            : const Color(0xFF4F6B88).withOpacity(0.35);
      canvas.drawLine(center, t, beam);
    }
  }

  @override
  bool shouldRepaint(covariant _StarMapPainter oldDelegate) =>
      oldDelegate.center != center ||
      oldDelegate.targets.length != targets.length;
}

// =============================================================================
// MODE C: 潮流波普贴纸板 (Playful Neo-Pop Editorial / Bento Zine)
// =============================================================================
class _NeoPopZineHome extends StatelessWidget {
  final _ZlHomeProps p;
  const _NeoPopZineHome({required this.p});

  static const _ink = Color(0xFF141414);
  static const _bg = Color(0xFFFFF6E5);
  static const _card = Color(0xFFFFFDF7);
  static const _coral = Color(0xFFFF5A36);
  static const _yellow = Color(0xFFFFD84D);
  static const _mint = Color(0xFFD7F5E9);
  static const _tints = [
    Color(0xFFD7F5E9),
    Color(0xFFFFF0A8),
    Color(0xFFD6ECFF),
    Color(0xFFFFE0D1),
  ];

  BoxDecoration _popBox(Color color, {double radius = 14, Offset offset = const Offset(4, 4)}) {
    return BoxDecoration(
      color: color,
      borderRadius: BorderRadius.circular(radius),
      border: Border.all(color: _ink, width: 2.5),
      boxShadow: [BoxShadow(color: _ink, offset: offset, blurRadius: 0)],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      color: _bg,
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
          child: Column(
            children: [
              // Playful top zine header
              Row(
                children: [
                  _rabbitBadge(size: 38, radius: 10, border: _ink),
                  const SizedBox(width: 10),
                  const Text(
                    'ZLDesk!',
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w900,
                      color: _ink,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Transform.rotate(
                    angle: -0.06,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 3),
                      decoration: _popBox(_yellow,
                          radius: 6, offset: const Offset(2, 2)),
                      child: const Text(
                        '0 配置!',
                        style: TextStyle(
                          fontSize: 10.5,
                          fontWeight: FontWeight.w900,
                          color: _ink,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 14),
                  const ZlModeSwitcher(neoPop: true),
                  const Spacer(),
                  _popAction(_yellow, Icons.healing, '急救修复', p.onOpenDoctor),
                  const SizedBox(width: 8),
                  _popAction(_card, Icons.tune, '设置', p.onOpenSettings),
                ],
              ),
              const SizedBox(height: 16),
              // Main bento zine grid
              Expanded(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Left tear-off ID ticket
                    SizedBox(
                      width: 330,
                      child: Container(
                        padding: const EdgeInsets.all(18),
                        decoration: _popBox(_card, radius: 18),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 10, vertical: 4),
                                  decoration: _popBox(
                                    p.online ? _mint : const Color(0xFFFFD6D6),
                                    radius: 999,
                                    offset: const Offset(2, 2),
                                  ),
                                  child: Text(
                                    p.online ? '● 本机在线' : '○ 已暂停',
                                    style: const TextStyle(
                                      fontSize: 11.5,
                                      fontWeight: FontWeight.w900,
                                      color: _ink,
                                    ),
                                  ),
                                ),
                                const Spacer(),
                                Switch(
                                  value: p.allowControl,
                                  activeColor: _ink,
                                  activeTrackColor: _mint,
                                  onChanged: (_) => p.onToggleAllowControl(),
                                ),
                              ],
                            ),
                            const SizedBox(height: 14),
                            const Text(
                              '本机票根 // MY ID',
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w900,
                                color: Color(0xFF555046),
                              ),
                            ),
                            const SizedBox(height: 6),
                            InkWell(
                              onTap: p.onCopyId,
                              child: Text(
                                p.idDisplay,
                                style: const TextStyle(
                                  fontSize: 32,
                                  fontWeight: FontWeight.w900,
                                  fontFamily: 'monospace',
                                  letterSpacing: 1.4,
                                  color: _ink,
                                ),
                              ),
                            ),
                            const SizedBox(height: 12),
                            Row(
                              children: [
                                Expanded(
                                  child: _popAction(
                                      _yellow, Icons.copy, '复制 ID', p.onCopyId),
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: _popAction(_mint, Icons.qr_code_2,
                                      '二维码', p.onShowQr),
                                ),
                              ],
                            ),
                            const SizedBox(height: 16),
                            const Divider(
                                color: _ink, thickness: 1.8, height: 1),
                            const SizedBox(height: 14),
                            const Text(
                              '连接密码',
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w900,
                                color: Color(0xFF555046),
                              ),
                            ),
                            const SizedBox(height: 6),
                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    p.showPassword
                                        ? (p.password.isEmpty
                                            ? '未设置'
                                            : p.password)
                                        : '••••••••',
                                    style: const TextStyle(
                                      fontSize: 17,
                                      fontWeight: FontWeight.w900,
                                      fontFamily: 'monospace',
                                      color: _ink,
                                    ),
                                  ),
                                ),
                                IconButton(
                                  onPressed: p.onToggleShowPassword,
                                  icon: Icon(
                                    p.showPassword
                                        ? Icons.visibility_off
                                        : Icons.visibility,
                                    color: _ink,
                                  ),
                                ),
                                TextButton(
                                  onPressed: p.onChangePassword,
                                  child: const Text(
                                    '改密码',
                                    style: TextStyle(
                                      color: _ink,
                                      fontWeight: FontWeight.w900,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const Spacer(),
                            InkWell(
                              onTap: p.onOpenDoctor,
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 14, vertical: 12),
                                decoration: _popBox(_yellow,
                                    radius: 12, offset: const Offset(3, 3)),
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: const [
                                    Icon(Icons.bolt, size: 18, color: _ink),
                                    SizedBox(width: 6),
                                    Text(
                                      '点不开？一键释放卡键！',
                                      style: TextStyle(
                                        fontSize: 12.5,
                                        fontWeight: FontWeight.w900,
                                        color: _ink,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: 16),
                    // Right: Bold connect bar + color-blocked tickets
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Container(
                            padding: const EdgeInsets.all(14),
                            decoration: _popBox(_card, radius: 16),
                            child: Row(
                              children: [
                                Expanded(
                                  child: TextField(
                                    controller: p.idController,
                                    onSubmitted: (v) => p.onConnect(v),
                                    style: const TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.w900,
                                      fontFamily: 'monospace',
                                      color: _ink,
                                    ),
                                    decoration: const InputDecoration(
                                      border: InputBorder.none,
                                      hintText: '输入对方 ID，一秒出发…',
                                      hintStyle: TextStyle(
                                        color: Color(0xFF7D766A),
                                        fontWeight: FontWeight.w700,
                                        fontSize: 15,
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 10),
                                InkWell(
                                  onTap: () =>
                                      p.onConnect(p.idController.text),
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 22, vertical: 13),
                                    decoration: _popBox(_coral,
                                        radius: 12,
                                        offset: const Offset(3, 3)),
                                    child: const Text(
                                      '连接 →',
                                      style: TextStyle(
                                        fontSize: 15,
                                        fontWeight: FontWeight.w900,
                                        color: Colors.white,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 14),
                          Expanded(
                            child: p.peers.isEmpty
                                ? Container(
                                    decoration: _popBox(_card, radius: 16),
                                    alignment: Alignment.center,
                                    child: const Text(
                                      '暂无常用设备，先在上面输入 ID 试连一台吧',
                                      style: TextStyle(
                                        color: Color(0xFF6B6559),
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  )
                                : GridView.builder(
                                    gridDelegate:
                                        const SliverGridDelegateWithFixedCrossAxisCount(
                                      crossAxisCount: 2,
                                      mainAxisSpacing: 12,
                                      crossAxisSpacing: 12,
                                      childAspectRatio: 2.05,
                                    ),
                                    itemCount: p.peers.length,
                                    itemBuilder: (_, i) {
                                      final peer = p.peers[i];
                                      final tint = _tints[i % _tints.length];
                                      return Container(
                                        padding: const EdgeInsets.all(14),
                                        decoration: _popBox(tint,
                                            radius: 16,
                                            offset: const Offset(3, 3)),
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Row(
                                              children: [
                                                Icon(_peerIcon(peer),
                                                    size: 20, color: _ink),
                                                const SizedBox(width: 8),
                                                Expanded(
                                                  child: Text(
                                                    _peerTitle(peer),
                                                    maxLines: 1,
                                                    overflow:
                                                        TextOverflow.ellipsis,
                                                    style: const TextStyle(
                                                      fontSize: 15,
                                                      fontWeight:
                                                          FontWeight.w900,
                                                      color: _ink,
                                                    ),
                                                  ),
                                                ),
                                                Container(
                                                  padding: const EdgeInsets
                                                      .symmetric(
                                                      horizontal: 7,
                                                      vertical: 2),
                                                  decoration: BoxDecoration(
                                                    color: peer.online
                                                        ? _ink
                                                        : Colors.white,
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                            999),
                                                    border: Border.all(
                                                        color: _ink,
                                                        width: 1.5),
                                                  ),
                                                  child: Text(
                                                    peer.online ? '在线' : '离线',
                                                    style: TextStyle(
                                                      fontSize: 10,
                                                      fontWeight:
                                                          FontWeight.w900,
                                                      color: peer.online
                                                          ? Colors.white
                                                          : _ink,
                                                    ),
                                                  ),
                                                ),
                                              ],
                                            ),
                                            const SizedBox(height: 4),
                                            Text(
                                              _formatId(peer.id),
                                              style: const TextStyle(
                                                fontSize: 12,
                                                fontFamily: 'monospace',
                                                fontWeight: FontWeight.w700,
                                                color: Color(0xFF423F38),
                                              ),
                                            ),
                                            const Spacer(),
                                            Row(
                                              children: [
                                                Expanded(
                                                  child: InkWell(
                                                    onTap: () =>
                                                        p.onConnect(peer.id),
                                                    child: Container(
                                                      padding: const EdgeInsets
                                                          .symmetric(
                                                          vertical: 6),
                                                      alignment:
                                                          Alignment.center,
                                                      decoration: BoxDecoration(
                                                        color: _ink,
                                                        borderRadius:
                                                            BorderRadius
                                                                .circular(8),
                                                      ),
                                                      child: const Text(
                                                        '秒连 →',
                                                        style: TextStyle(
                                                          fontSize: 12,
                                                          fontWeight:
                                                              FontWeight.w900,
                                                          color: Colors.white,
                                                        ),
                                                      ),
                                                    ),
                                                  ),
                                                ),
                                                const SizedBox(width: 8),
                                                InkWell(
                                                  onTap: () => p.onConnect(
                                                      peer.id,
                                                      fileTransfer: true),
                                                  child: Container(
                                                    padding: const EdgeInsets
                                                        .symmetric(
                                                        horizontal: 10,
                                                        vertical: 6),
                                                    decoration: BoxDecoration(
                                                      color: Colors.white,
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                              8),
                                                      border: Border.all(
                                                          color: _ink,
                                                          width: 1.8),
                                                    ),
                                                    child: const Text(
                                                      '文件',
                                                      style: TextStyle(
                                                        fontSize: 12,
                                                        fontWeight:
                                                            FontWeight.w900,
                                                        color: _ink,
                                                      ),
                                                    ),
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ],
                                        ),
                                      );
                                    },
                                  ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _popAction(
      Color color, IconData icon, String label, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: _popBox(color, radius: 10, offset: const Offset(2, 2)),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 15, color: _ink),
            const SizedBox(width: 5),
            Text(
              label,
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w900,
                color: _ink,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// =============================================================================
// Shared 4-Step One-Click Doctor Modal (styled for active layout mode)
// =============================================================================
Future<void> showZlDoctorDialog({
  required BuildContext context,
  required ZlLayoutMode mode,
  required bool svcStopped,
  required int connectStatus,
  required bool canScreenRecording,
  required bool isProcessTrust,
  required VoidCallback onToggleSvc,
}) async {
  String modStatus = '可点击一键释放 stuck Command / Option / Control / Shift';
  bool releasing = false;

  Future<void> releaseModifiers(StateSetter setState) async {
    setState(() {
      releasing = true;
      modStatus = '正在释放修饰键标志位…';
    });
    if (Platform.isMacOS) {
      try {
        final script = '/Users/bright/Documents/zhuanshu/ops/release-stuck-modifiers.sh';
        if (File(script).existsSync()) {
          final r = await Process.run('/bin/bash', [script]);
          final out = (r.stdout ?? '').toString().trim();
          setState(() {
            modStatus = r.exitCode == 0
                ? (out.isNotEmpty ? out : '已释放修饰键')
                : '释放失败 (exit ${r.exitCode})';
          });
        } else {
          final r = await Process.run('swift', [
            '-e',
            'import CoreGraphics; let s = CGEventSource(stateID: .combinedSessionState); for k: CGKeyCode in [0x37,0x36,0x3A,0x3D,0x3B,0x3E,0x38,0x3C] { if let e = CGEvent(keyboardEventSource: s, virtualKey: k, keyDown: false) { e.type = .flagsChanged; e.flags = []; e.post(tap: .cghidEventTap) } }; print("OK")'
          ]);
          setState(() {
            modStatus = r.exitCode == 0 ? '已释放全部修饰键 (FlagsChanged)' : '释放失败';
          });
        }
      } catch (e) {
        setState(() => modStatus = '执行异常: $e');
      }
    } else {
      setState(() => modStatus = '当前系统无需 macOS 修饰键释放');
    }
    setState(() => releasing = false);
  }

  final isDark = mode == ZlLayoutMode.spatial;
  await showDialog(
    context: context,
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, setState) {
        final bg = isDark
            ? const Color(0xFF0D1B2E)
            : (mode == ZlLayoutMode.neopop
                ? const Color(0xFFFFFDF7)
                : const Color(0xFFF4F1EB));
        final fg = isDark ? const Color(0xFFEAF3FF) : const Color(0xFF1A1A1A);
        final muted =
            isDark ? const Color(0xFF91A8C3) : const Color(0xFF5D5950);
        return AlertDialog(
          backgroundColor: bg,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
            side: BorderSide(
              color: mode == ZlLayoutMode.neopop
                  ? const Color(0xFF141414)
                  : (isDark
                      ? const Color(0xFF2CE3C6)
                      : const Color(0xFFC8C2B6)),
              width: mode == ZlLayoutMode.neopop ? 2.5 : 1.5,
            ),
          ),
          title: Row(
            children: [
              Icon(Icons.healing,
                  color: isDark
                      ? const Color(0xFFF6C453)
                      : const Color(0xFFEC5A29)),
              const SizedBox(width: 8),
              Text('一键修复与自检',
                  style: TextStyle(fontWeight: FontWeight.w900, color: fg)),
            ],
          ),
          content: SizedBox(
            width: 480,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _doctorRow(
                  ok: !svcStopped,
                  title: '1. 系统服务状态',
                  subtitle: svcStopped ? '服务已暂停，点击右侧恢复' : '后台服务运行正常',
                  fg: fg,
                  muted: muted,
                  trailing: svcStopped
                      ? TextButton(
                          onPressed: () {
                            onToggleSvc();
                            Navigator.of(ctx).pop();
                          },
                          child: const Text('启动服务'),
                        )
                      : null,
                ),
                const SizedBox(height: 10),
                _doctorRow(
                  ok: connectStatus == 1,
                  title: '2. 网络与中继连通',
                  subtitle: connectStatus == 1
                      ? '服务器连接正常（就绪）'
                      : '正在连接或网络异常',
                  fg: fg,
                  muted: muted,
                ),
                const SizedBox(height: 10),
                _doctorRow(
                  ok: !Platform.isMacOS ||
                      (canScreenRecording && isProcessTrust),
                  title: '3. 系统权限状态',
                  subtitle: !Platform.isMacOS
                      ? '当前平台无需 macOS TCC 权限'
                      : '屏幕录制: ${canScreenRecording ? "已开启" : "未开启"} · 辅助功能: ${isProcessTrust ? "已开启" : "未开启"}',
                  fg: fg,
                  muted: muted,
                  trailing: Platform.isMacOS &&
                          (!canScreenRecording || !isProcessTrust)
                      ? TextButton(
                          onPressed: () async {
                            final uri = Uri.parse(!canScreenRecording
                                ? 'x-apple.systempreferences:com.apple.preference.security?Privacy_ScreenCapture'
                                : 'x-apple.systempreferences:com.apple.preference.security?Privacy_Accessibility');
                            await launchUrl(uri);
                          },
                          child: const Text('去开启'),
                        )
                      : null,
                ),
                const SizedBox(height: 10),
                _doctorRow(
                  ok: true,
                  title: '4. 键盘修饰键防卡死',
                  subtitle: modStatus,
                  fg: fg,
                  muted: muted,
                  trailing: FilledButton(
                    onPressed:
                        releasing ? null : () => releaseModifiers(setState),
                    child: Text(releasing ? '释放中…' : '释放卡键'),
                  ),
                ),
              ],
            ),
          ),
          actions: [
            FilledButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: const Text('关闭'),
            ),
          ],
        );
      },
    ),
  );
}

Widget _doctorRow({
  required bool ok,
  required String title,
  required String subtitle,
  required Color fg,
  required Color muted,
  Widget? trailing,
}) {
  return Container(
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(12),
      border: Border.all(
        color: ok ? const Color(0xFF19B36B).withOpacity(0.4) : Colors.amber,
      ),
    ),
    child: Row(
      children: [
        Icon(
          ok ? Icons.check_circle : Icons.warning_amber_rounded,
          color: ok ? const Color(0xFF19B36B) : Colors.amber,
          size: 20,
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title,
                  style: TextStyle(
                      fontSize: 13.5, fontWeight: FontWeight.w800, color: fg)),
              const SizedBox(height: 2),
              Text(subtitle, style: TextStyle(fontSize: 11.5, color: muted)),
            ],
          ),
        ),
        if (trailing != null) trailing,
      ],
    ),
  );
}
