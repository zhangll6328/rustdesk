import 'package:flutter/material.dart';
import 'package:flutter_hbb/common.dart';
import 'package:flutter_hbb/models/peer_model.dart';
import 'package:flutter_hbb/models/platform_model.dart';

/// Signature metadata for each integrated AI workstation node.
class AiNodeSpec {
  final String key;
  final String title;
  final String role;
  final Color color;
  final IconData icon;

  const AiNodeSpec({
    required this.key,
    required this.title,
    required this.role,
    required this.color,
    required this.icon,
  });
}

const List<AiNodeSpec> kAiNodes = [
  AiNodeSpec(
    key: 'antigravity',
    title: 'Antigravity',
    role: '主控调度 · Mac mini',
    color: Color(0xFF38BDF8),
    icon: Icons.bolt_rounded,
  ),
  AiNodeSpec(
    key: 'zcode',
    title: 'ZCode',
    role: '代码与自动任务',
    color: Color(0xFF818CF8),
    icon: Icons.code_rounded,
  ),
  AiNodeSpec(
    key: 'dsh',
    title: 'DSH',
    role: '协同终端 · 节点',
    color: Color(0xFF34D399),
    icon: Icons.hub_rounded,
  ),
];

/// Shared AI Workstation cockpit panel for both Desktop and Mobile home pages.
class AiCockpitSection extends StatefulWidget {
  final List<Peer> peers;
  final String lastRemoteId;
  final bool compact;

  const AiCockpitSection({
    Key? key,
    required this.peers,
    required this.lastRemoteId,
    this.compact = false,
  }) : super(key: key);

  @override
  State<AiCockpitSection> createState() => _AiCockpitSectionState();
}

class _AiCockpitSectionState extends State<AiCockpitSection> {
  int _selectedIndex = 0;
  final Map<String, String> _boundHosts = {};

  @override
  void initState() {
    super.initState();
    _loadBindings();
  }

  void _loadBindings() {
    for (final node in kAiNodes) {
      final val = bind.mainGetLocalOption(key: 'zldesk-ai-host-${node.key}');
      if (val.isNotEmpty) {
        _boundHosts[node.key] = val;
      }
    }
  }

  Peer? _findPeer(String id) {
    for (final p in widget.peers) {
      if (p.id == id) return p;
    }
    return null;
  }

  String? _resolveTargetId(AiNodeSpec node) {
    final bound = _boundHosts[node.key];
    if (bound != null && bound.isNotEmpty) return bound;
    if (widget.lastRemoteId.isNotEmpty) return widget.lastRemoteId;
    if (widget.peers.isNotEmpty) return widget.peers.first.id;
    return null;
  }

  String _peerLabel(String? id) {
    if (id == null || id.isEmpty) return '待绑定主机';
    final peer = _findPeer(id);
    if (peer == null) return id;
    if (peer.alias.isNotEmpty) return '${peer.alias} · $id';
    if (peer.hostname.isNotEmpty) return '${peer.hostname} · $id';
    return id;
  }

  Future<void> _showBindDialog(AiNodeSpec node) async {
    final ctrl = TextEditingController(text: _boundHosts[node.key] ?? '');
    final isDark = Theme.of(context).brightness == Brightness.dark;
    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        title: Row(
          children: [
            Icon(node.icon, color: node.color, size: 20),
            const SizedBox(width: 8),
            Text('绑定 ${node.title} 主机', style: const TextStyle(fontSize: 16)),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '输入目标设备连接码（留空则自动跟随最近连接主机）：',
              style: TextStyle(
                fontSize: 12,
                color: isDark ? Colors.white70 : Colors.black54,
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: ctrl,
              decoration: InputDecoration(
                hintText: '例如 1676779604',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
                isDense: true,
              ),
            ),
            if (widget.peers.isNotEmpty) ...[
              const SizedBox(height: 10),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: widget.peers.take(4).map((p) {
                  final label = p.alias.isNotEmpty
                      ? p.alias
                      : (p.hostname.isNotEmpty ? p.hostname : p.id);
                  return ActionChip(
                    label: Text(label, style: const TextStyle(fontSize: 11)),
                    onPressed: () => ctrl.text = p.id,
                  );
                }).toList(),
              ),
            ],
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: Text(translate('Cancel')),
          ),
          ElevatedButton(
            onPressed: () async {
              final next = ctrl.text.trim();
              await bind.mainSetLocalOption(
                key: 'zldesk-ai-host-${node.key}',
                value: next,
              );
              if (mounted) {
                setState(() {
                  if (next.isEmpty) {
                    _boundHosts.remove(node.key);
                  } else {
                    _boundHosts[node.key] = next;
                  }
                });
              }
              if (ctx.mounted) Navigator.of(ctx).pop();
            },
            child: Text(translate('OK')),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final selectedNode = kAiNodes[_selectedIndex];
    final targetId = _resolveTargetId(selectedNode);
    final surfaceColor =
        isDark ? const Color(0xFF0E172A) : const Color(0xFFF8FAFC);
    final borderColor =
        isDark ? const Color(0xFF1E293B) : const Color(0xFFE2E8F0);

    return Container(
      margin: EdgeInsets.symmetric(
        horizontal: widget.compact ? 2 : 12,
        vertical: widget.compact ? 4 : 8,
      ),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: surfaceColor,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: borderColor, width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(7),
                child: Image.asset(
                  'assets/zldesk_rabbit.png',
                  width: 24,
                  height: 24,
                  fit: BoxFit.cover,
                ),
              ),
              const SizedBox(width: 8),
              const Text(
                'AI 工作台',
                style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
              ),
              const SizedBox(width: 8),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                decoration: BoxDecoration(
                  color: const Color(0xFF38BDF8).withOpacity(0.14),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: const Text(
                  'Antigravity · ZCode · DSH',
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF38BDF8),
                  ),
                ),
              ),
              const Spacer(),
              if (targetId != null)
                Text(
                  _peerLabel(targetId),
                  style: TextStyle(
                    fontSize: 11,
                    color: isDark ? Colors.white60 : Colors.black54,
                  ),
                ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: List.generate(kAiNodes.length, (i) {
              final node = kAiNodes[i];
              final isSelected = i == _selectedIndex;
              final nodeTarget = _resolveTargetId(node);
              final peer = nodeTarget != null ? _findPeer(nodeTarget) : null;
              final isOnline = peer?.online ?? false;
              return Expanded(
                child: Padding(
                  padding: EdgeInsets.only(right: i < kAiNodes.length - 1 ? 8 : 0),
                  child: Material(
                    color: isSelected
                        ? node.color.withOpacity(isDark ? 0.14 : 0.10)
                        : (isDark
                            ? const Color(0xFF152038)
                            : Colors.white),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(11),
                      side: BorderSide(
                        color: isSelected ? node.color : borderColor,
                        width: isSelected ? 1.4 : 1,
                      ),
                    ),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(11),
                      onTap: () => setState(() => _selectedIndex = i),
                      onLongPress: () => _showBindDialog(node),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 9),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Icon(node.icon, size: 15, color: node.color),
                                const SizedBox(width: 5),
                                Expanded(
                                  child: Text(
                                    node.title,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontSize: 12.5,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                                Container(
                                  width: 7,
                                  height: 7,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: isOnline
                                        ? const Color(0xFF22C55E)
                                        : (nodeTarget != null
                                            ? const Color(0xFF64748B)
                                            : Colors.transparent),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 3),
                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    _boundHosts[node.key]?.isNotEmpty == true
                                        ? _boundHosts[node.key]!
                                        : node.role,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontSize: 10.5,
                                      color: isDark
                                          ? Colors.white60
                                          : Colors.black54,
                                    ),
                                  ),
                                ),
                                InkWell(
                                  onTap: () => _showBindDialog(node),
                                  child: Icon(
                                    Icons.tune_rounded,
                                    size: 13,
                                    color: isDark
                                        ? Colors.white38
                                        : Colors.black38,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              );
            }),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _ActionPill(
                icon: Icons.desktop_mac_rounded,
                label: '桌面控制',
                primary: true,
                accent: selectedNode.color,
                enabled: targetId != null,
                onTap: targetId == null ? null : () => connect(context, targetId),
              ),
              _ActionPill(
                icon: Icons.terminal_rounded,
                label: '终端',
                accent: selectedNode.color,
                enabled: targetId != null,
                onTap: targetId == null
                    ? null
                    : () => connect(context, targetId, isTerminal: true),
              ),
              _ActionPill(
                icon: Icons.folder_open_rounded,
                label: '文件传输',
                accent: selectedNode.color,
                enabled: targetId != null,
                onTap: targetId == null
                    ? null
                    : () => connect(context, targetId, isFileTransfer: true),
              ),
              _ActionPill(
                icon: Icons.visibility_outlined,
                label: '仅观看',
                accent: selectedNode.color,
                enabled: targetId != null,
                onTap: targetId == null
                    ? null
                    : () => connect(context, targetId, isViewCamera: true),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ActionPill extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color accent;
  final bool primary;
  final bool enabled;
  final VoidCallback? onTap;

  const _ActionPill({
    required this.icon,
    required this.label,
    required this.accent,
    this.primary = false,
    this.enabled = true,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bg = primary
        ? (enabled ? accent : accent.withOpacity(0.35))
        : (isDark ? const Color(0xFF152038) : Colors.white);
    final fg = primary
        ? const Color(0xFF091223)
        : (enabled
            ? (isDark ? Colors.white : const Color(0xFF0F172A))
            : Colors.grey);

    return Material(
      color: bg,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(9),
        side: primary
            ? BorderSide.none
            : BorderSide(
                color:
                    isDark ? const Color(0xFF26334D) : const Color(0xFFE2E8F0),
              ),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(9),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 7),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 15, color: fg),
              const SizedBox(width: 5),
              Text(
                label,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: primary ? FontWeight.w700 : FontWeight.w500,
                  color: fg,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
