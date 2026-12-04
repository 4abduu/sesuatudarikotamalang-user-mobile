import '../../../core/utils/date_formatter.dart';
import 'package:flutter/material.dart';
import 'package:flutter_slidable/flutter_slidable.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_shadows.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../data/models/notification_model.dart';
import '../../auth/viewmodel/auth_view_model.dart';
import '../viewmodel/notifications_view_model.dart';
import '../../../shared/app_scaffold.dart';

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<NotificationsViewModel>().fetchNotifications();
    });
  }

  @override
  void dispose() {
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;
    final maxScroll = _scrollController.position.maxScrollExtent;
    final currentScroll = _scrollController.position.pixels;
    if (maxScroll - currentScroll <= 200) {
      context.read<NotificationsViewModel>().loadMore();
    }
  }

  Future<void> _handleDeleteAll(NotificationsViewModel provider) async {
    final count = provider.total;
    if (count <= 0) return;

    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Hapus Semua Notifikasi'),
        content: Text('Hapus $count notifikasi? Tindakan ini tidak bisa dibatalkan.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: TextButton.styleFrom(foregroundColor: AppColors.destructive),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );

    if (confirm != true || !mounted) return;

    try {
      await provider.deleteAll();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Semua notifikasi telah dihapus.')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Gagal menghapus notifikasi: $e')),
        );
      }
    }
  }

  Future<void> _handleDeleteOne(NotificationsViewModel provider, NotificationModel n) async {
    try {
      await provider.deleteOne(n.id);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Gagal menghapus notifikasi: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthViewModel>();
    if (!auth.isAuthenticated) {
      return AppScaffold(
        title: 'Notifikasi',
        body: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.lock, size: 48, color: AppColors.muted),
              const SizedBox(height: 12),
              Text('Masuk untuk melihat notifikasi', style: AppTextStyles.h3),
              const SizedBox(height: 16),
              ElevatedButton(onPressed: () => context.push('/login'), child: const Text('Masuk')),
            ],
          ),
        ),
      );
    }
    final provider = context.watch<NotificationsViewModel>();
    final items = provider.notifications;
    final total = provider.total;

    return AppScaffold(
      title: 'Notifikasi',
      body: Column(
        children: [
          if (total > 0 || provider.unreadCount > 0)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 10, 12, 0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  if (total > 0)
                    IconButton(
                      icon: const Icon(Icons.delete_outline, size: 20, color: AppColors.foreground),
                      tooltip: 'Hapus semua ($total)',
                      onPressed: () => _handleDeleteAll(provider),
                    ),
                  if (provider.unreadCount > 0)
                    TextButton(
                      onPressed: () => provider.markAllRead(),
                      child: const Text(
                        'Tandai dibaca',
                        style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.foreground),
                      ),
                    ),
                ],
              ),
            ),
          Expanded(
            child: RefreshIndicator(
        onRefresh: () => provider.fetchNotifications(),
        child: provider.isLoading && items.isEmpty
            ? const Center(child: CircularProgressIndicator())
            : items.isEmpty
                ? ListView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    children: const [
                      SizedBox(height: 120),
                      EmptyState(icon: Icons.notifications_none, title: 'Belum ada notifikasi'),
                    ],
                  )
                : ListView.builder(
                    controller: _scrollController,
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
                    itemCount: items.length + (provider.isLoadingMore ? 1 : 0),
                    itemBuilder: (_, i) {
                      if (i == items.length) {
                        return const Padding(
                          padding: EdgeInsets.symmetric(vertical: 16),
                          child: Center(
                            child: SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.primary),
                            ),
                          ),
                        );
                      }
                      final n = items[i];
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: Slidable(
                          key: ValueKey(n.id),
                          endActionPane: ActionPane(
                            motion: const ScrollMotion(),
                            extentRatio: 0.25,
                            children: [
                              SlidableAction(
                                onPressed: (_) => _handleDeleteOne(provider, n),
                                backgroundColor: AppColors.destructive,
                                foregroundColor: Colors.white,
                                icon: Icons.delete_outline,
                                label: 'Hapus',
                                borderRadius: BorderRadius.circular(20),
                              ),
                            ],
                          ),
                          child: _NotificationCard(
                            notification: n,
                            onTap: () => provider.markRead(n.id),
                          ),
                        ),
                      );
                    },
                  ),
      ),
          ),
        ],
      ),
    );
  }
}

class _NotificationCard extends StatelessWidget {
  final NotificationModel notification;
  final VoidCallback onTap;
  const _NotificationCard({required this.notification, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final n = notification;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: n.read ? AppColors.border : AppColors.primary.withValues(alpha: 0.25)),
            boxShadow: AppShadows.soft,
          ),
          child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(color: AppColors.primary.withValues(alpha: 0.1), shape: BoxShape.circle),
              child: Icon(_typeIcon(n.type), color: AppColors.primary, size: 16),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    n.title,
                    style: GoogleFonts.baloo2(
                      fontSize: 13,
                      height: 1.25,
                      color: AppColors.foreground,
                      fontWeight: n.read ? FontWeight.w500 : FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    formatNotificationBody(n.body),
                    style: GoogleFonts.poppins(fontSize: 12, height: 1.35, color: AppColors.muted),
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  Text(formatDateTimeWib(n.date), style: AppTextStyles.caption.copyWith(fontSize: 10, color: AppColors.muted)),
                ],
              ),
            ),
            if (!n.read) ...[
              const SizedBox(width: 8),
              Container(width: 8, height: 8, decoration: const BoxDecoration(color: AppColors.primary, shape: BoxShape.circle)),
            ],
          ]),
        ),
      ),
    );
  }

  IconData _typeIcon(NotificationType t) {
    switch (t) {
      case NotificationType.order:
      case NotificationType.pesananUpdate:
        return Icons.shopping_bag_outlined;
      case NotificationType.review:
      case NotificationType.ulasanBaru:
        return Icons.star;
      case NotificationType.creator:
      case NotificationType.pengajuanDiterima:
      case NotificationType.pengajuanDitolak:
        return Icons.schedule;
      case NotificationType.stokMenipis:
        return Icons.inventory_2_outlined;
      case NotificationType.produkMendekatiBatas:
        return Icons.hourglass_bottom;
      case NotificationType.produkDitarik:
        return Icons.unpublished_outlined;
      case NotificationType.produkDisetujui:
        return Icons.check_circle_outline;
      case NotificationType.produkDitolak:
        return Icons.cancel_outlined;
      case NotificationType.produkDisembunyikan:
        return Icons.visibility_off_outlined;
      case NotificationType.liburTerdampak:
        return Icons.event_busy;
      case NotificationType.laporanFinal:
        return Icons.bar_chart;
      case NotificationType.system:
      case NotificationType.umum:
        return Icons.notifications_none;
    }
  }
}
