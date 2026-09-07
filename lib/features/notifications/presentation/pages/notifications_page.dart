import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../core/network/api_client.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/ui/youv_ui.dart';
import '../../../auth/presentation/bloc/auth_cubit.dart';
import '../../data/models/notification_model.dart';
import '../../data/services/notification_api.dart';

class NotificationsPage extends StatefulWidget {
  const NotificationsPage({super.key});

  @override
  State<NotificationsPage> createState() => _NotificationsPageState();
}

class _NotificationsPageState extends State<NotificationsPage> {
  List<NotificationModel> _items = const [];
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  Future<void> _load() async {
    final loggedIn = context.read<AuthCubit>().state.isLoggedIn;
    if (!loggedIn) {
      if (!mounted) return;
      setState(() {
        _items = const [];
        _loading = false;
        _error = null;
      });
      return;
    }

    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      final api = NotificationApi(context.read<ApiClient>());
      final items = await api.getNotifications();
      if (!mounted) return;
      setState(() {
        _items = items;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = e.toString().replaceFirst('Exception: ', '');
        _items = const [];
      });
    }
  }

  Future<void> _openLink(String url) async {
    final uri = Uri.tryParse(url.trim());
    if (uri == null) return;
    await launchUrl(uri, mode: LaunchMode.externalApplication);
  }

  @override
  Widget build(BuildContext context) {
    final loggedIn = context.watch<AuthCubit>().state.isLoggedIn;
    final unread = _items.where((n) => !n.isRead).length;

    return Scaffold(
      backgroundColor: const Color(0xFFFFF0F2),
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(8, 8, 20, 0),
              child: Row(
                children: [
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.arrow_back_rounded),
                    color: AppColors.primaryDeep,
                  ),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Notifications',
                          style: YouvText.display(context)?.copyWith(
                            fontSize: 26,
                            fontWeight: FontWeight.w800,
                            color: AppColors.primaryDeep,
                          ),
                        ),
                        Text(
                          unread > 0
                              ? '$unread unread'
                              : (_items.isEmpty
                                  ? 'Stay updated on orders & offers'
                                  : '${_items.length} notification${_items.length == 1 ? '' : 's'}'),
                          style: YouvText.meta(context)?.copyWith(
                            color: AppColors.subText,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            Expanded(
              child: !loggedIn
                  ? _EmptyNotifications(
                      title: 'Sign in to view notifications',
                      subtitle: 'Order updates and offers will show up here.',
                    )
                  : _loading
                      ? const _NotificationsShimmer()
                      : RefreshIndicator(
                          color: AppColors.primaryDeep,
                          onRefresh: _load,
                          child: _error != null && _items.isEmpty
                              ? ListView(
                                  physics:
                                      const AlwaysScrollableScrollPhysics(),
                                  padding: const EdgeInsets.all(24),
                                  children: [
                                    const SizedBox(height: 80),
                                    const Icon(
                                      Icons.error_outline_rounded,
                                      size: 48,
                                      color: AppColors.error,
                                    ),
                                    const SizedBox(height: 16),
                                    Text(
                                      'Couldn’t load notifications',
                                      textAlign: TextAlign.center,
                                      style: YouvText.title(context),
                                    ),
                                    const SizedBox(height: 8),
                                    Text(
                                      _error!,
                                      textAlign: TextAlign.center,
                                      style: YouvText.meta(context)?.copyWith(
                                        color: AppColors.subText,
                                      ),
                                    ),
                                    const SizedBox(height: 20),
                                    Center(
                                      child: FilledButton(
                                        onPressed: _load,
                                        style: FilledButton.styleFrom(
                                          backgroundColor:
                                              AppColors.primaryDeep,
                                        ),
                                        child: const Text('Retry'),
                                      ),
                                    ),
                                  ],
                                )
                              : _items.isEmpty
                                  ? ListView(
                                      physics:
                                          const AlwaysScrollableScrollPhysics(),
                                      children: const [
                                        SizedBox(height: 80),
                                        _EmptyNotifications(
                                          title: 'No notifications yet',
                                          subtitle:
                                              'We’ll let you know about orders, appointments, and offers.',
                                        ),
                                      ],
                                    )
                                  : ListView.separated(
                                      physics:
                                          const AlwaysScrollableScrollPhysics(
                                        parent: BouncingScrollPhysics(),
                                      ),
                                      padding: const EdgeInsets.fromLTRB(
                                        16,
                                        8,
                                        16,
                                        32,
                                      ),
                                      itemCount: _items.length,
                                      separatorBuilder: (_, _) =>
                                          const SizedBox(height: 10),
                                      itemBuilder: (context, i) {
                                        final item = _items[i];
                                        return _NotificationTile(
                                          notification: item,
                                          onTap: item.linkUrl.isEmpty
                                              ? null
                                              : () => _openLink(item.linkUrl),
                                        );
                                      },
                                    ),
                        ),
            ),
          ],
        ),
      ),
    );
  }
}

class _NotificationTile extends StatelessWidget {
  const _NotificationTile({
    required this.notification,
    this.onTap,
  });

  final NotificationModel notification;
  final VoidCallback? onTap;

  IconData get _icon {
    switch (notification.iconKind) {
      case IconDataForType.order:
        return Icons.local_shipping_outlined;
      case IconDataForType.appointment:
        return Icons.event_available_rounded;
      case IconDataForType.offer:
        return Icons.local_offer_outlined;
      case IconDataForType.general:
        return Icons.notifications_none_rounded;
    }
  }

  @override
  Widget build(BuildContext context) {
    final unread = !notification.isRead;

    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: unread
                  ? AppColors.primary.withValues(alpha: 0.35)
                  : AppColors.hairline,
            ),
            color: unread ? const Color(0xFFFFF7F8) : Colors.white,
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: AppColors.tint,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: notification.imageUrl.isNotEmpty
                    ? ClipRRect(
                        borderRadius: BorderRadius.circular(14),
                        child: Image.network(
                          notification.imageUrl,
                          fit: BoxFit.cover,
                          errorBuilder: (_, _, _) => Icon(
                            _icon,
                            color: AppColors.primaryDeep,
                          ),
                        ),
                      )
                    : Icon(_icon, color: AppColors.primaryDeep),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            notification.title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: YouvText.meta(context)?.copyWith(
                              fontWeight: FontWeight.w800,
                              fontSize: 14,
                              color: AppColors.primaryDeep,
                            ),
                          ),
                        ),
                        if (unread)
                          Container(
                            width: 8,
                            height: 8,
                            margin: const EdgeInsets.only(left: 6),
                            decoration: const BoxDecoration(
                              color: AppColors.danger,
                              shape: BoxShape.circle,
                            ),
                          ),
                      ],
                    ),
                    if (notification.body.isNotEmpty) ...[
                      const SizedBox(height: 4),
                      Text(
                        notification.body,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: YouvText.meta(context)?.copyWith(
                          fontSize: 12,
                          color: AppColors.subText,
                          height: 1.35,
                        ),
                      ),
                    ],
                    if (notification.timeLabel.isNotEmpty) ...[
                      const SizedBox(height: 8),
                      Text(
                        notification.timeLabel,
                        style: YouvText.meta(context)?.copyWith(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: AppColors.subText,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _EmptyNotifications extends StatelessWidget {
  const _EmptyNotifications({
    required this.title,
    required this.subtitle,
  });

  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 32),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 88,
            height: 88,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(28),
              border: Border.all(color: AppColors.hairline),
            ),
            child: const Icon(
              Icons.notifications_none_rounded,
              size: 40,
              color: AppColors.primaryDeep,
            ),
          ),
          const SizedBox(height: 20),
          Text(
            title,
            textAlign: TextAlign.center,
            style: YouvText.title(context)?.copyWith(fontSize: 20),
          ),
          const SizedBox(height: 8),
          Text(
            subtitle,
            textAlign: TextAlign.center,
            style: YouvText.meta(context)?.copyWith(
              color: AppColors.subText,
              height: 1.45,
            ),
          ),
        ],
      ),
    );
  }
}

class _NotificationsShimmer extends StatefulWidget {
  const _NotificationsShimmer();

  @override
  State<_NotificationsShimmer> createState() => _NotificationsShimmerState();
}

class _NotificationsShimmerState extends State<_NotificationsShimmer>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..repeat();
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _ctrl,
      builder: (context, _) {
        return ListView.separated(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
          itemCount: 6,
          separatorBuilder: (_, _) => const SizedBox(height: 10),
          itemBuilder: (_, _) => Container(
            height: 88,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(18),
              gradient: LinearGradient(
                begin: Alignment(-1 + 2 * _ctrl.value, 0),
                end: Alignment(1 + 2 * _ctrl.value, 0),
                colors: const [
                  Color(0xFFF3D6DA),
                  Color(0xFFFFF0F2),
                  Color(0xFFF3D6DA),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
