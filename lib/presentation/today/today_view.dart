import 'dart:typed_data';
import '../../theme/app_theme.dart';
import '../../l10n/app_localizations.dart';
import '../../l10n/labels.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/visits.dart';
import '../log_visit/log_visit_cubit.dart';
import '../log_visit/log_visit_view.dart';
import 'today_cubit.dart';
import 'today_state.dart';

class TodayView extends StatefulWidget {
  const TodayView({super.key});

  @override
  State<TodayView> createState() => _TodayViewState();
}

class _TodayViewState extends State<TodayView> {
  late final AppLifecycleListener listener;
  @override
  void initState() {
    super.initState();
    listener = AppLifecycleListener(
      onResume: context.read<TodayCubit>().refresh,
    );
  }

  @override
  void dispose() {
    listener.dispose();
    super.dispose();
  }

  Future<void> _log(BuildContext context) async {
    final cubit = context.read<TodayCubit>();
    final saved = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => BlocProvider(
          create: (_) => LogVisitCubit(
            context.read<VisitRepository>(),
            context.read<CapturePhoto>(),
          ),
          child: const LogVisitView(),
        ),
      ),
    );
    if (saved == true) await cubit.refresh();
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    final cubit = context.read<TodayCubit>();
    return Scaffold(
      bottomNavigationBar: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 18),
          child: FilledButton.icon(
            onPressed: () => _log(context),
            icon: const Icon(Icons.add),
            label: Text(strings.logVisit),
          ),
        ),
      ),
      body: SafeArea(
        child: BlocBuilder<TodayCubit, TodayState>(
          builder: (context, state) {
            final visits = state.day.visits;
            final pending = state.day.pending;
            final status = state.loading
                ? strings.checking
                : !state.online
                ? strings.offline
                : state.busy
                ? strings.syncing
                : pending > 0
                ? strings.retrySync
                : strings.syncedAll;
            return RefreshIndicator(
              onRefresh: cubit.refresh,
              child: CustomScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                slivers: [
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(20, 16, 20, 18),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              const Icon(
                                Icons.route_rounded,
                                color: AppColors.primary,
                                size: 28,
                              ),
                              const SizedBox(width: 6),
                              Text(
                                strings.appName,
                                style: TextStyle(
                                  fontWeight: FontWeight.w900,
                                  fontSize: 21,
                                  letterSpacing: -0.8,
                                ),
                              ),
                              const Spacer(),
                              Flexible(
                                child: TextButton.icon(
                                  onPressed: cubit.refresh,
                                  style: TextButton.styleFrom(
                                    backgroundColor: state.online
                                        ? AppColors.onlineFill
                                        : AppColors.offlineFill,
                                    foregroundColor: state.online
                                        ? AppColors.primary
                                        : AppColors.warning,
                                  ),
                                  icon: Icon(
                                    !state.online
                                        ? Icons.cloud_off_outlined
                                        : pending > 0
                                        ? Icons.sync
                                        : Icons.cloud_done_outlined,
                                    size: 18,
                                  ),
                                  label: Text(status),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 30),
                          Text(
                            MaterialLocalizations.of(
                              context,
                            ).formatFullDate(DateTime.now()),
                            style: const TextStyle(
                              color: AppColors.muted,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          const SizedBox(height: 5),
                          Text(
                            strings.todayTitle(visits.length),
                            style: const TextStyle(
                              fontSize: 31,
                              fontWeight: FontWeight.w800,
                              letterSpacing: -1,
                            ),
                          ),
                          if (state.error)
                            TextButton(
                              onPressed: cubit.refresh,
                              child: Text(strings.readError),
                            )
                          else if (pending > 0)
                            Padding(
                              padding: const EdgeInsets.only(top: 10),
                              child: Text(
                                strings.pendingCount(pending),
                                style: const TextStyle(
                                  color: AppColors.warning,
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                  if (visits.isEmpty)
                    SliverFillRemaining(
                      hasScrollBody: false,
                      child: Center(
                        child: state.loading
                            ? const CircularProgressIndicator()
                            : state.error
                            ? const SizedBox.shrink()
                            : Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  DecoratedBox(
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      color: AppColors.illustration,
                                    ),
                                    child: Padding(
                                      padding: EdgeInsets.all(28),
                                      child: Icon(
                                        Icons.storefront_rounded,
                                        size: 76,
                                        color: AppColors.primary,
                                      ),
                                    ),
                                  ),
                                  SizedBox(height: 22),
                                  Text(
                                    strings.emptyTitle,
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 22,
                                    ),
                                  ),
                                  SizedBox(height: 6),
                                  Text(
                                    strings.emptyHint,
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      height: 1.5,
                                      color: AppColors.muted,
                                      fontSize: 16,
                                    ),
                                  ),
                                  SizedBox(height: 56),
                                ],
                              ),
                      ),
                    )
                  else
                    SliverList.builder(
                      itemCount: visits.length,
                      itemBuilder: (_, i) => _VisitCard(visits[i]),
                    ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

class _VisitCard extends StatelessWidget {
  const _VisitCard(this.visit);
  final Visit visit;

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    final color = visit.synced ? AppColors.primary : AppColors.pending;
    final icon = switch (visit.outcome) {
      Outcome.order => Icons.shopping_bag_outlined,
      Outcome.followUp => Icons.event_repeat,
      Outcome.declined => Icons.remove_shopping_cart_outlined,
      Outcome.closed => Icons.lock_outline,
    };
    final badge = CircleAvatar(
      backgroundColor: AppColors.iconFill,
      child: Icon(icon),
    );
    return Container(
      margin: const EdgeInsets.fromLTRB(20, 0, 20, 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              if (!visit.hasPhoto)
                badge
              else
                ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: _Thumbnail(
                    key: ValueKey(visit.id),
                    id: visit.id,
                    badge: badge,
                  ),
                ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      visit.shop,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      strings.outcomeLabel(visit.outcome),
                      style: const TextStyle(color: AppColors.muted),
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (visit.note.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 12),
              child: Text(visit.note, style: const TextStyle(fontSize: 15)),
            ),
          const Divider(height: 26, color: AppColors.divider),
          Row(
            children: [
              Text(TimeOfDay.fromDateTime(visit.time).format(context)),
              const Spacer(),
              Icon(
                visit.synced ? Icons.cloud_done_outlined : Icons.schedule,
                size: 17,
                color: color,
              ),
              const SizedBox(width: 5),
              Text(
                visit.synced ? strings.synced : strings.pending,
                style: TextStyle(color: color, fontWeight: FontWeight.w600),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Thumbnail extends StatefulWidget {
  const _Thumbnail({super.key, required this.id, required this.badge});
  final String id;
  final Widget badge;
  @override
  State<_Thumbnail> createState() => _ThumbnailState();
}

class _ThumbnailState extends State<_Thumbnail> {
  late final Future<Uint8List?> bytes = context.read<VisitRepository>().photo(
    widget.id,
  );
  @override
  Widget build(BuildContext context) => FutureBuilder<Uint8List?>(
    future: bytes,
    builder: (_, snapshot) {
      final data = snapshot.data;
      if (data == null) return widget.badge;
      return Image.memory(
        data,
        width: 48,
        height: 48,
        cacheWidth: 180,
        fit: BoxFit.cover,
        errorBuilder: (_, _, _) => widget.badge,
      );
    },
  );
}
