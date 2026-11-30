import 'dart:async';

import 'package:flutter/material.dart';

import '../../common.dart';
import '../../consts.dart';
import '../../models/platform_model.dart';
import '../../models/server_model.dart';

class ConnectionPermissionBoard extends StatefulWidget {
  const ConnectionPermissionBoard({Key? key, required this.client})
      : super(key: key);

  final Client client;

  @override
  State<ConnectionPermissionBoard> createState() =>
      _ConnectionPermissionBoardState();
}

class _ConnectionPermissionBoardState extends State<ConnectionPermissionBoard> {
  Client get client => widget.client;

  Widget _permissionTile({
    required IconData icon,
    required String label,
    required String name,
    required bool enabled,
    required ValueChanged<bool> update,
    required bool canModify,
  }) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHighest.withOpacity(0.55),
        borderRadius: BorderRadius.circular(13),
        border: Border.all(
          color: theme.colorScheme.outlineVariant.withOpacity(0.5),
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 30,
            height: 30,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: theme.colorScheme.primaryContainer,
              borderRadius: BorderRadius.circular(9),
            ),
            child: Icon(
              icon,
              size: 17,
              color: theme.colorScheme.onPrimaryContainer,
            ),
          ),
          const SizedBox(width: 7),
          Expanded(
            child: Text(
              label,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.labelSmall?.copyWith(
                fontWeight: FontWeight.w600,
                height: 1.1,
              ),
            ),
          ),
          const SizedBox(width: 2),
          Transform.scale(
            scale: 0.78,
            child: Switch.adaptive(
              value: enabled,
              onChanged: canModify
                  ? (value) => checkClickTime(client.id, () {
                        bind.cmSwitchPermission(
                          connId: client.id,
                          name: name,
                          enabled: value,
                        );
                        setState(() => update(value));
                      })
                  : null,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final canModifyPermission =
        bind.mainGetBuildinOption(key: kOptionEnablePermChangeInAcceptWindow) !=
            'N';
    final permissions = client.type_() == ClientType.camera
        ? [
            _permissionTile(
              icon: Icons.volume_up_rounded,
              label: translate('Enable audio'),
              name: 'audio',
              enabled: client.audio,
              canModify: canModifyPermission,
              update: (value) => client.audio = value,
            ),
            _permissionTile(
              icon: Icons.videocam_rounded,
              label: translate('Enable recording session'),
              name: 'recording',
              enabled: client.recording,
              canModify: canModifyPermission,
              update: (value) => client.recording = value,
            ),
          ]
        : [
            _permissionTile(
              icon: Icons.keyboard_rounded,
              label: translate('Enable keyboard/mouse'),
              name: 'keyboard',
              enabled: client.keyboard,
              canModify: canModifyPermission,
              update: (value) => client.keyboard = value,
            ),
            _permissionTile(
              icon: Icons.assignment_rounded,
              label: translate('Enable clipboard'),
              name: 'clipboard',
              enabled: client.clipboard,
              canModify: canModifyPermission,
              update: (value) => client.clipboard = value,
            ),
            _permissionTile(
              icon: Icons.volume_up_rounded,
              label: translate('Enable audio'),
              name: 'audio',
              enabled: client.audio,
              canModify: canModifyPermission,
              update: (value) => client.audio = value,
            ),
            _permissionTile(
              icon: Icons.upload_file_rounded,
              label: translate('Enable file copy and paste'),
              name: 'file',
              enabled: client.file,
              canModify: canModifyPermission,
              update: (value) => client.file = value,
            ),
            _permissionTile(
              icon: Icons.restart_alt_rounded,
              label: translate('Enable remote restart'),
              name: 'restart',
              enabled: client.restart,
              canModify: canModifyPermission,
              update: (value) => client.restart = value,
            ),
            _permissionTile(
              icon: Icons.videocam_rounded,
              label: translate('Enable recording session'),
              name: 'recording',
              enabled: client.recording,
              canModify: canModifyPermission,
              update: (value) => client.recording = value,
            ),
            if (isWindows)
              _permissionTile(
                icon: Icons.block_rounded,
                label: translate('Enable blocking user input'),
                name: 'block_input',
                enabled: client.blockInput,
                canModify: canModifyPermission,
                update: (value) => client.blockInput = value,
              ),
            if (bind.mainSupportedPrivacyModeImpls() != '[]')
              _permissionTile(
                icon: Icons.visibility_off_rounded,
                label: translate('Enable privacy mode'),
                name: 'privacy_mode',
                enabled: client.privacyMode,
                canModify: canModifyPermission,
                update: (value) => client.privacyMode = value,
              ),
          ];

    final theme = Theme.of(context);
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.all(5),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: theme.colorScheme.outlineVariant.withOpacity(0.65),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.admin_panel_settings_outlined,
                size: 20,
                color: theme.colorScheme.primary,
              ),
              const SizedBox(width: 8),
              Text(
                translate('Permissions'),
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          LayoutBuilder(
            builder: (context, constraints) {
              final crossAxisCount = constraints.maxWidth < 300 ? 1 : 2;
              final itemWidth =
                  (constraints.maxWidth - 8 * (crossAxisCount - 1)) /
                      crossAxisCount;
              return GridView.count(
                crossAxisCount: crossAxisCount,
                childAspectRatio: itemWidth / 58,
                mainAxisSpacing: 8,
                crossAxisSpacing: 8,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                children: permissions,
              );
            },
          ),
        ],
      ),
    );
  }
}

void checkClickTime(int id, VoidCallback callback) async {
  if (allowRemoteCMModification()) {
    callback();
    return;
  }
  final clickCallbackTime = DateTime.now().millisecondsSinceEpoch;
  await bind.cmCheckClickTime(connId: id);
  Timer(const Duration(milliseconds: 120), () async {
    final delta = clickCallbackTime - await bind.cmGetClickTime();
    if (delta > 120) callback();
  });
}

bool allowRemoteCMModification() {
  return option2bool(
    kOptionAllowRemoteCmModification,
    bind.mainGetLocalOption(key: kOptionAllowRemoteCmModification),
  );
}
