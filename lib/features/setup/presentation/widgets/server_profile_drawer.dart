import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:stash_app_flutter/l10n/app_localizations.dart';

import '../../../../core/data/auth/auth_mode.dart';
import '../../../../core/data/auth/auth_provider.dart';
import '../../../../core/data/auth/auth_service.dart';
import '../../../../core/data/preferences/secure_storage_provider.dart';
import '../../domain/models/server_profile.dart';
import '../../../../core/presentation/theme/app_theme.dart';
import '../../../../core/tv/android_tv_provider.dart';
import '../../../../core/tv/tv_focus_widgets.dart';
import '../providers/connection_provider.dart';
import '../providers/server_profiles_provider.dart';
import '../../../../core/utils/app_log_store.dart';

class ServerProfileDrawer extends ConsumerStatefulWidget {
  final ServerProfile? profile;

  const ServerProfileDrawer({super.key, this.profile});

  @override
  ConsumerState<ServerProfileDrawer> createState() =>
      _ServerProfileDrawerState();
}

class _ServerProfileDrawerState extends ConsumerState<ServerProfileDrawer> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameController;
  late TextEditingController _urlController;
  late TextEditingController _apiKeyController;
  late TextEditingController _usernameController;
  late TextEditingController _passwordController;
  late AuthMode _authMode;
  late final String _profileId;
  bool _isSaving = false;
  bool _loginFailed = false;
  bool _allowSelfSignedCertificates = false;
  bool _isTesting = false;
  String? _testResult;
  bool _obscureApiKey = true;
  bool _obscurePassword = true;
  bool _showAdvancedAuth = false;
  final FocusNode _basicAuthFocusNode = FocusNode(debugLabel: 'tv_auth_basic');
  final FocusNode _testButtonFocusNode = FocusNode(
    debugLabel: 'tv_test_connection',
  );
  final FocusNode _saveButtonFocusNode = FocusNode(
    debugLabel: 'tv_save_profile',
  );

  @override
  void initState() {
    super.initState();
    _profileId =
        widget.profile?.id ?? DateTime.now().millisecondsSinceEpoch.toString();
    _nameController = TextEditingController(text: widget.profile?.name);
    _urlController = TextEditingController(text: widget.profile?.baseUrl);
    _apiKeyController = TextEditingController();
    _usernameController = TextEditingController();
    _passwordController = TextEditingController();
    _authMode = widget.profile?.authMode ?? AuthMode.apiKey;
    _allowSelfSignedCertificates =
        widget.profile?.allowSelfSignedCertificates ?? false;
    _showAdvancedAuth =
        _authMode == AuthMode.basic || _authMode == AuthMode.bearer;

    if (widget.profile != null) {
      unawaited(_loadCredentials());
    }
  }

  Future<void> _loadCredentials() async {
    final secureStorage = ref.read(secureStorageProvider);
    final profileId = widget.profile!.id;
    final apiKey = await secureStorage.read(
      key: 'profile_${profileId}_api_key',
    );
    final username = await secureStorage.read(
      key: 'profile_${profileId}_username',
    );
    final password = await secureStorage.read(
      key: 'profile_${profileId}_password',
    );

    if (mounted) {
      setState(() {
        _apiKeyController.text = apiKey ?? '';
        _usernameController.text = username ?? '';
        _passwordController.text = password ?? '';
      });
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _urlController.dispose();
    _apiKeyController.dispose();
    _usernameController.dispose();
    _passwordController.dispose();
    _basicAuthFocusNode.dispose();
    _testButtonFocusNode.dispose();
    _saveButtonFocusNode.dispose();
    super.dispose();
  }

  void _ensureTvNodeVisible(FocusNode node) {
    if (!mounted || !AndroidTvScope.read(context)) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (node.canRequestFocus) {
        node.requestFocus();
      }
      final ctx = node.context;
      if (ctx != null) {
        unawaited(
          Scrollable.ensureVisible(
            ctx,
            alignmentPolicy: ScrollPositionAlignmentPolicy.keepVisibleAtEnd,
            duration: const Duration(milliseconds: 160),
            curve: Curves.easeOutCubic,
          ),
        );
      }
    });
  }

  Future<void> _testConnection() async {
    if (_isTesting || _isSaving || !_formKey.currentState!.validate()) return;

    setState(() {
      _isTesting = true;
      _testResult = null;
    });

    try {
      final baseUrl = _urlController.text.trim();
      final username = _usernameController.text.trim();
      final password = _passwordController.text;
      var cookieHeader = '';

      final tempProfile = ServerProfile(
        id: 'test',
        name: _nameController.text,
        baseUrl: baseUrl,
        authMode: _authMode,
        allowSelfSignedCertificates: _allowSelfSignedCertificates,
      );

      if (_authMode == AuthMode.password) {
        setState(() => _testResult = 'Attempting login...');
        final service = await AuthService.create(profile: tempProfile);
        final endpointUri = Uri.parse(baseUrl);
        final loggedIn = await service.login(
          graphqlEndpoint: endpointUri,
          username: username,
          password: password,
        );

        if (!mounted) return;
        if (!loggedIn) {
          setState(
            () => _testResult = 'Error: Login failed. Check credentials.',
          );
          return;
        }

        cookieHeader = await service.cookieHeaderFor(requestUri: endpointUri);
        if (!mounted) return;
        if (cookieHeader.isEmpty) {
          setState(
            () => _testResult = 'Error: Login failed. Check credentials.',
          );
          return;
        }
      }

      final profilesNotifier = ref.read(serverProfilesProvider.notifier);
      await profilesNotifier.updateProfileCredentials(
        profileId: 'test',
        apiKey: _apiKeyController.text,
        username: username,
        password: password,
        cookieHeader: cookieHeader,
      );

      // We only need to refresh the top-level status provider.
      // Riverpod will handle the invalidation chain for profileGraphqlClient
      // and its credential dependencies.
      if (!mounted) return;
      final result = await ref.refresh(
        connectionStatusProvider(tempProfile).future,
      );
      if (!mounted) return;
      setState(() {
        _testResult = result;
      });
    } on Exception catch (e, stackTrace) {
      AppLogStore.instance.addError(
        'testConnection',
        e,
        stackTrace,
        source: 'server_profile_drawer',
      );
      if (!mounted) return;
      setState(() {
        _testResult = 'Error: $e';
      });
    } finally {
      if (mounted) {
        setState(() {
          _isTesting = false;
        });
        _ensureTvNodeVisible(_testButtonFocusNode);
      }
    }
  }

  Future<void> _save() async {
    if (_isSaving || _isTesting || !_formKey.currentState!.validate()) return;
    setState(() {
      _isSaving = true;
      _loginFailed = false;
    });
    try {
      await _saveProfile();
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
        _ensureTvNodeVisible(_saveButtonFocusNode);
      }
    }
  }

  Future<void> _saveProfile() async {
    final id = _profileId;

    final notifier = ref.read(serverProfilesProvider.notifier);

    // Write credentials FIRST to ensure they are available when the profile list updates
    await notifier.updateProfileCredentials(
      profileId: id,
      apiKey: _apiKeyController.text,
      username: _usernameController.text,
      password: _passwordController.text,
    );
    if (!mounted) return;

    final profile = ServerProfile(
      id: id,
      name: _nameController.text.isEmpty ? null : _nameController.text,
      baseUrl: _urlController.text,
      authMode: _authMode,
      allowSelfSignedCertificates: _allowSelfSignedCertificates,
    );

    if (ref.read(serverProfilesProvider).any((saved) => saved.id == id)) {
      await notifier.updateProfile(profile);
    } else {
      await notifier.addProfile(profile);
    }
    if (!mounted) return;

    final activeProfile = ref.read(activeProfileProvider);
    final isSavedProfileActive = activeProfile?.id == id;
    if (isSavedProfileActive) {
      final authNotifier = ref.read(authProvider.notifier);
      await authNotifier.setMode(_authMode);
      await authNotifier.updateUsername(_usernameController.text);
      await authNotifier.updatePassword(_passwordController.text);
      if (!mounted) return;

      if (_authMode == AuthMode.password) {
        final loggedIn = await authNotifier.login();
        if (!mounted) return;
        if (!loggedIn) {
          setState(() => _loginFailed = true);
          return;
        }
      } else {
        await authNotifier.refreshCookieHeader();
      }
      if (!mounted) return;
    }

    if (mounted) {
      Navigator.of(context).pop();
    }
  }

  Future<void> _delete() async {
    final l10n = AppLocalizations.of(context)!;
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => TvModalFocusTrap(
        child: AlertDialog(
          title: Text(l10n.settings_server_profile_delete),
          content: Text(l10n.settings_server_profile_delete_confirm),
          actions: [
            TextButton(
              autofocus: AndroidTvScope.of(context),
              onPressed: () => Navigator.of(context).pop(false),
              child: Text(l10n.common_cancel),
            ),
            TextButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: Text(
                l10n.settings_server_profile_delete,
                style: context.textTheme.labelLarge?.copyWith(
                  color: Theme.of(context).colorScheme.error,
                ),
              ),
            ),
          ],
        ),
      ),
    );

    if (confirm == true) {
      await ref
          .read(serverProfilesProvider.notifier)
          .removeProfile(widget.profile!.id);
      if (!mounted) return;
      if (mounted) {
        Navigator.of(context).pop();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isAndroidTv = AndroidTvScope.of(context);

    return TvModalFocusTrap(
      child: Container(
        padding: EdgeInsets.only(
          // Using MediaQuery.viewInsetsOf(context) instead of MediaQuery.of(context).viewInsets
          // to prevent unnecessary rebuilds when other MediaQuery properties change.
          bottom: MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: SingleChildScrollView(
          child: Padding(
            padding: EdgeInsets.all(context.dimensions.spacingLarge),
            child: Form(
              key: _formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    widget.profile == null
                        ? l10n.settings_server_profile_add
                        : l10n.settings_server_profile_edit,
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                  const SizedBox(height: 24),
                  TvTextFieldGate(
                    autofocus: true,
                    moveFocusNextOnSubmit: true,
                    builder: (context, focusNode, onEditingComplete) =>
                        TextFormField(
                          controller: _nameController,
                          focusNode: focusNode,
                          onEditingComplete: onEditingComplete,
                          textInputAction: TextInputAction.next,
                          decoration: InputDecoration(
                            labelText: l10n.settings_server_profile_name,
                            border: const OutlineInputBorder(),
                          ),
                        ),
                  ),
                  const SizedBox(height: 16),
                  TvTextFieldGate(
                    moveFocusNextOnSubmit: true,
                    builder: (context, focusNode, onEditingComplete) =>
                        TextFormField(
                          controller: _urlController,
                          focusNode: focusNode,
                          onEditingComplete: onEditingComplete,
                          keyboardType: TextInputType.url,
                          textInputAction: TextInputAction.next,
                          decoration: InputDecoration(
                            labelText: l10n.common_url,
                            hintText: l10n.settings_server_url_example,
                            border: const OutlineInputBorder(),
                          ),
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return 'URL is required';
                            }
                            return null;
                          },
                        ),
                  ),
                  TvFocusOutline(
                    child: CheckboxListTile(
                      contentPadding: isAndroidTv
                          ? const EdgeInsets.symmetric(horizontal: 12)
                          : EdgeInsets.zero,
                      title: Text(l10n.settings_server_allow_self_signed),
                      value: _allowSelfSignedCertificates,
                      onChanged: (value) => setState(
                        () => _allowSelfSignedCertificates = value ?? false,
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  Text(
                    l10n.settings_server_auth_method,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 8),
                  _buildAuthModeSelector(l10n),
                  const SizedBox(height: 16),
                  _buildAuthFields(l10n),
                  const SizedBox(height: 24),
                  if (_testResult != null) ...[
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: _testResult!.startsWith('Error')
                            ? Theme.of(context).colorScheme.errorContainer
                            : Theme.of(context).colorScheme.secondaryContainer,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        _testResult!,
                        style: context.textTheme.bodyMedium?.copyWith(
                          color: _testResult!.startsWith('Error')
                              ? Theme.of(context).colorScheme.onErrorContainer
                              : Theme.of(context)
                                    .colorScheme
                                    .onSecondaryContainer,
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                  ],
                  if (_loginFailed) ...[
                    Semantics(
                      liveRegion: true,
                      child: Text(
                        l10n.settings_server_login_failed,
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.error,
                        ),
                      ),
                    ),
                    SizedBox(height: context.dimensions.spacingMedium),
                  ],
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          focusNode: isAndroidTv ? _testButtonFocusNode : null,
                          onPressed: _isTesting || _isSaving
                              ? (isAndroidTv ? () {} : null)
                              : _testConnection,
                          icon: _isTesting
                              ? const SizedBox(
                                  width: 16,
                                  height: 16,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                  ),
                                )
                              : const Icon(Icons.sync),
                          label: Text(l10n.settings_server_test),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Wrap(
                    alignment: WrapAlignment.end,
                    spacing: context.dimensions.spacingSmall,
                    runSpacing: context.dimensions.spacingSmall,
                    children: [
                      if (widget.profile != null)
                        IconButton(
                          onPressed: _isSaving ? null : _delete,
                          icon: Icon(
                            Icons.delete_outline,
                            color: Theme.of(context).colorScheme.error,
                          ),
                          tooltip: l10n.settings_server_profile_delete,
                        ),
                      TextButton(
                        onPressed: () => Navigator.of(context).pop(),
                        child: Text(l10n.common_cancel),
                      ),
                      ElevatedButton(
                        focusNode: isAndroidTv ? _saveButtonFocusNode : null,
                        onPressed: _isSaving || _isTesting
                            ? (isAndroidTv ? () {} : null)
                            : _save,
                        child: Text(l10n.common_save),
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
  }

  Widget _buildAuthModeSelector(AppLocalizations l10n) {
    final visibleModes = AuthMode.values.where((mode) {
      if (_showAdvancedAuth) return true;
      return mode == AuthMode.apiKey || mode == AuthMode.password;
    }).toList();

    if (AndroidTvScope.of(context)) {
      final colorScheme = Theme.of(context).colorScheme;
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ...visibleModes.map((mode) {
            final selected = _authMode == mode;
            return TvFocusOutline(
              child: Semantics(
                inMutuallyExclusiveGroup: true,
                checked: selected,
                child: ListTile(
                  focusNode: mode == AuthMode.basic
                      ? _basicAuthFocusNode
                      : null,
                  leading: Icon(
                    selected
                        ? Icons.radio_button_checked
                        : Icons.radio_button_off,
                    color: selected
                        ? colorScheme.primary
                        : colorScheme.onSurfaceVariant,
                  ),
                  title: Text(_getAuthModeLabel(mode, l10n)),
                  subtitle: Text(_getAuthModeDescription(mode, l10n)),
                  selected: selected,
                  contentPadding: const EdgeInsets.symmetric(horizontal: 12),
                  onTap: () => setState(() => _authMode = mode),
                ),
              ),
            );
          }),
          if (!_showAdvancedAuth)
            Align(
              alignment: Alignment.center,
              child: TextButton(
                onPressed: () {
                  setState(() => _showAdvancedAuth = true);
                  WidgetsBinding.instance.addPostFrameCallback((_) {
                    if (mounted && _basicAuthFocusNode.canRequestFocus) {
                      _basicAuthFocusNode.requestFocus();
                    }
                  });
                },
                child: Text(l10n.details_show_more),
              ),
            ),
        ],
      );
    }

    return RadioGroup<AuthMode>(
      groupValue: _authMode,
      onChanged: (value) {
        if (value != null) {
          setState(() => _authMode = value);
        }
      },
      child: Column(
        children: [
          ...visibleModes.map((mode) {
            return RadioListTile<AuthMode>(
              title: Text(_getAuthModeLabel(mode, l10n)),
              subtitle: Text(_getAuthModeDescription(mode, l10n)),
              value: mode,
              contentPadding: EdgeInsets.zero,
            );
          }),
          if (!_showAdvancedAuth)
            TextButton(
              onPressed: () => setState(() => _showAdvancedAuth = true),
              child: Text(l10n.details_show_more),
            ),
        ],
      ),
    );
  }

  String _getAuthModeLabel(AuthMode mode, AppLocalizations l10n) {
    switch (mode) {
      case AuthMode.apiKey:
        return l10n.settings_server_auth_apikey;
      case AuthMode.password:
        return l10n.settings_server_auth_password;
      case AuthMode.basic:
        return l10n.settings_server_auth_basic;
      case AuthMode.bearer:
        return l10n.settings_server_auth_bearer;
    }
  }

  String _getAuthModeDescription(AuthMode mode, AppLocalizations l10n) {
    switch (mode) {
      case AuthMode.apiKey:
        return l10n.settings_server_auth_apikey_desc;
      case AuthMode.password:
        return l10n.settings_server_auth_password_desc;
      case AuthMode.basic:
        return l10n.settings_server_auth_basic_desc;
      case AuthMode.bearer:
        return l10n.settings_server_auth_bearer_desc;
    }
  }

  Widget _buildAuthFields(AppLocalizations l10n) {
    final isAndroidTv = AndroidTvScope.of(context);
    if (_authMode == AuthMode.apiKey || _authMode == AuthMode.bearer) {
      final visibilityButton = IconButton(
        icon: Icon(_obscureApiKey ? Icons.visibility : Icons.visibility_off),
        tooltip: _obscureApiKey ? l10n.common_show : l10n.common_hide,
        onPressed: () => setState(() => _obscureApiKey = !_obscureApiKey),
      );

      if (isAndroidTv) {
        return Row(
          children: [
            Expanded(
              child: TvTextFieldGate(
                builder: (context, focusNode, onEditingComplete) =>
                    TextFormField(
                      controller: _apiKeyController,
                      focusNode: focusNode,
                      onEditingComplete: onEditingComplete,
                      textInputAction: TextInputAction.done,
                      decoration: InputDecoration(
                        labelText: _authMode == AuthMode.apiKey
                            ? l10n.settings_server_auth_apikey
                            : l10n.common_token,
                        border: const OutlineInputBorder(),
                      ),
                      obscureText: _obscureApiKey,
                    ),
              ),
            ),
            const SizedBox(width: 8),
            visibilityButton,
          ],
        );
      }

      return TextFormField(
        controller: _apiKeyController,
        textInputAction: TextInputAction.done,
        decoration: InputDecoration(
          labelText: _authMode == AuthMode.apiKey
              ? l10n.settings_server_auth_apikey
              : l10n.common_token,
          border: const OutlineInputBorder(),
          suffixIcon: visibilityButton,
        ),
        obscureText: _obscureApiKey,
      );
    } else {
      final passwordVisibilityButton = IconButton(
        icon: Icon(_obscurePassword ? Icons.visibility : Icons.visibility_off),
        tooltip: _obscurePassword ? l10n.common_show : l10n.common_hide,
        onPressed: () => setState(() => _obscurePassword = !_obscurePassword),
      );

      return Column(
        children: [
          TvTextFieldGate(
            moveFocusNextOnSubmit: true,
            builder: (context, focusNode, onEditingComplete) => TextFormField(
              controller: _usernameController,
              focusNode: focusNode,
              onEditingComplete: onEditingComplete,
              textInputAction: TextInputAction.next,
              decoration: InputDecoration(
                labelText: l10n.settings_server_username,
                border: const OutlineInputBorder(),
              ),
            ),
          ),
          const SizedBox(height: 16),
          if (isAndroidTv)
            Row(
              children: [
                Expanded(
                  child: TvTextFieldGate(
                    builder: (context, focusNode, onEditingComplete) =>
                        TextFormField(
                          controller: _passwordController,
                          focusNode: focusNode,
                          onEditingComplete: onEditingComplete,
                          textInputAction: TextInputAction.done,
                          decoration: InputDecoration(
                            labelText: l10n.settings_server_password,
                            border: const OutlineInputBorder(),
                          ),
                          obscureText: _obscurePassword,
                        ),
                  ),
                ),
                const SizedBox(width: 8),
                passwordVisibilityButton,
              ],
            )
          else
            TextFormField(
              controller: _passwordController,
              textInputAction: TextInputAction.done,
              decoration: InputDecoration(
                labelText: l10n.settings_server_password,
                border: const OutlineInputBorder(),
                suffixIcon: passwordVisibilityButton,
              ),
              obscureText: _obscurePassword,
            ),
        ],
      );
    }
  }
}
