import '../../theme/app_theme.dart';
import '../../l10n/app_localizations.dart';
import '../../l10n/labels.dart';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/visits.dart';
import 'log_visit_cubit.dart';
import 'log_visit_state.dart';

class LogVisitView extends StatefulWidget {
  const LogVisitView({super.key});
  @override
  State<LogVisitView> createState() => _LogVisitViewState();
}

class _LogVisitViewState extends State<LogVisitView> {
  final shop = TextEditingController(), note = TextEditingController();
  @override
  void dispose() {
    shop.dispose();
    note.dispose();
    super.dispose();
  }

  Widget label(String text) => Padding(
    padding: const EdgeInsets.only(top: 22, bottom: 10),
    child: Text(
      text,
      style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    final cubit = context.read<LogVisitCubit>();
    return BlocConsumer<LogVisitCubit, LogVisitState>(
      listener: (context, state) {
        if (state.saved) Navigator.pop(context, true);
      },
      builder: (context, state) => PopScope(
        canPop: !state.busy,
        child: Scaffold(
          appBar: AppBar(
            title: Text(
              strings.logVisit,
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            centerTitle: true,
          ),
          body: SafeArea(
            child: AbsorbPointer(
              absorbing: state.busy,
              child: ListView(
                keyboardDismissBehavior:
                    ScrollViewKeyboardDismissBehavior.onDrag,
                padding: const EdgeInsets.fromLTRB(22, 0, 22, 24),
                children: [
                  label(strings.shopName),
                  TextField(
                    controller: shop,
                    textCapitalization: TextCapitalization.words,
                    textInputAction: TextInputAction.done,
                    decoration: InputDecoration(
                      hintText: strings.shopHint,
                      prefixIcon: Icon(Icons.storefront_outlined),
                    ),
                  ),
                  label(strings.outcome),
                  Wrap(
                    spacing: 8,
                    runSpacing: 6,
                    children: [
                      for (final value in Outcome.values)
                        ChoiceChip(
                          label: Text(strings.outcomeLabel(value)),
                          selected: state.outcome == value,
                          onSelected: (_) => cubit.select(value),
                          selectedColor: AppColors.selected,
                          backgroundColor: AppColors.surface,
                          showCheckmark: false,
                          side: BorderSide(
                            color: state.outcome == value
                                ? Theme.of(context).colorScheme.primary
                                : AppColors.outline,
                          ),
                        ),
                    ],
                  ),
                  label(strings.note),
                  TextField(
                    controller: note,
                    textCapitalization: TextCapitalization.sentences,
                    minLines: 3,
                    maxLines: 6,
                    decoration: InputDecoration(hintText: strings.noteHint),
                  ),
                  const SizedBox(height: 16),
                  if (state.photo == null)
                    Align(
                      alignment: Alignment.centerLeft,
                      child: TextButton.icon(
                        icon: const Icon(Icons.add_a_photo_outlined),
                        label: Text(strings.addPhoto),
                        onPressed: cubit.capture,
                      ),
                    )
                  else
                    Row(
                      children: [
                        Image.memory(
                          state.photo!,
                          width: 90,
                          height: 72,
                          fit: BoxFit.cover,
                        ),
                        TextButton(
                          onPressed: cubit.removePhoto,
                          child: Text(strings.removePhoto),
                        ),
                      ],
                    ),
                  const SizedBox(height: 24),
                  if (state.error != null)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: Text(
                        switch (state.error!) {
                          FormError.cameraError => strings.cameraError,
                          FormError.shopError => strings.shopError,
                          FormError.outcomeError => strings.outcomeError,
                          FormError.saveError => strings.saveError,
                        },
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.error,
                        ),
                      ),
                    ),
                  FilledButton.icon(
                    onPressed: state.busy
                        ? null
                        : () => cubit.save(shop.text, note.text),
                    icon: const Icon(Icons.check),
                    label: Text(strings.saveVisit),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    strings.localSave,
                    textAlign: TextAlign.center,
                    style: TextStyle(color: AppColors.muted),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
