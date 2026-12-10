// ===================== ХАРИТАИ ФАЙЛ =====================
// Вазифа: «ФИРИСТОДАН БА…» (FORWARD) — интихоби якчанд чат.
// Ҷустуҷӯ · рӯйхати чатҳо бо ☑ · тугмаи «Фиристодан (N)».
// Натиҷа: рӯйхати chatId-ҳои интихобшуда (ё null — бекор).
// (Ҷустуҷӯ: "▶" — шарҳи ҳар қисм дар поён)
// ==========================================================
import 'package:flutter/material.dart';
import 'package:team3/pages/chat/models/chat_model.dart';
import 'package:team3/shared/design/app_colors.dart';
import 'package:team3/shared/design/app_sizes.dart';
import 'package:team3/shared/design/app_text_styles.dart';
import 'package:team3/shared/widgets/avatar_view.dart';

// ▶ ВАРАҚРО МЕКУШОЯД.
Future<List<int>?> showForwardSheet(
  BuildContext context,
  Future<List<ChatModel>> chats,
) {
  return showModalBottomSheet<List<int>>(
    context: context,
    isScrollControlled: true,
    backgroundColor: AppColors.background,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(
        top: Radius.circular(AppSizes.radiusLarge),
      ),
    ),
    builder: (_) => FractionallySizedBox(
      heightFactor: 0.8,
      child: _ForwardSheet(chats: chats),
    ),
  );
}

class _ForwardSheet extends StatefulWidget {
  const _ForwardSheet({required this.chats});

  final Future<List<ChatModel>> chats;

  @override
  State<_ForwardSheet> createState() => _ForwardSheetState();
}

class _ForwardSheetState extends State<_ForwardSheet> {
  final Set<int> _picked = {};
  String _q = '';

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const SizedBox(height: AppSizes.m),
        Container(
          width: 40,
          height: 4,
          decoration: BoxDecoration(
            color: AppColors.divider,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        const Padding(
          padding: EdgeInsets.all(AppSizes.m),
          child: Text('Фиристодан ба…', style: AppTextStyles.title),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSizes.l),
          child: TextField(
            onChanged: (v) => setState(() => _q = v.trim().toLowerCase()),
            decoration: InputDecoration(
              hintText: 'Ҷустуҷӯ',
              prefixIcon: const Icon(Icons.search),
              isDense: true,
              filled: true,
              fillColor: AppColors.inputFill,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(AppSizes.radius),
                borderSide: BorderSide.none,
              ),
            ),
          ),
        ),
        Expanded(
          child: FutureBuilder<List<ChatModel>>(
            future: widget.chats,
            builder: (context, snap) {
              if (!snap.hasData) {
                return const Center(child: CircularProgressIndicator());
              }
              final list = snap.data!
                  .where((c) => c.userName.toLowerCase().contains(_q))
                  .toList();
              if (list.isEmpty) {
                return const Center(
                  child: Text('Чат нест', style: AppTextStyles.secondary),
                );
              }
              return ListView.builder(
                itemCount: list.length,
                itemBuilder: (_, i) {
                  final c = list[i];
                  final on = _picked.contains(c.chatId);
                  return ListTile(
                    leading: AvatarView(image: c.userImage),
                    title: Text(c.userName, style: AppTextStyles.username),
                    trailing: Icon(
                      on ? Icons.check_circle : Icons.circle_outlined,
                      color: on ? AppColors.primary : AppColors.textSecondary,
                    ),
                    onTap: () => setState(
                      () =>
                          on ? _picked.remove(c.chatId) : _picked.add(c.chatId),
                    ),
                  );
                },
              );
            },
          ),
        ),
        SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.all(AppSizes.l),
            child: ElevatedButton(
              onPressed: _picked.isEmpty
                  ? null
                  : () => Navigator.pop(context, _picked.toList()),
              child: Text(
                _picked.isEmpty
                    ? 'Фиристодан'
                    : 'Фиристодан (${_picked.length})',
              ),
            ),
          ),
        ),
      ],
    );
  }
}
