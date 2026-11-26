import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../view_model.dart';

// 全局快捷键, 焦点落在子树内即生效
class AppShortcuts extends StatelessWidget {
  final MainViewModel vm;
  final Widget child;
  const AppShortcuts({required this.vm, required this.child, super.key});

  @override
  Widget build(BuildContext context) {
    return CallbackShortcuts(
      bindings: <ShortcutActivator, VoidCallback>{
        const SingleActivator(LogicalKeyboardKey.keyF, control: true): () {
          if (vm.canSearch) vm.openSearch();
        },
        const SingleActivator(LogicalKeyboardKey.keyG, control: true): () =>
            showGotoLineDialog(context, vm),
        const SingleActivator(LogicalKeyboardKey.f3): vm.nextSearchMatch,
        const SingleActivator(LogicalKeyboardKey.f3, shift: true):
            vm.prevSearchMatch,
        const SingleActivator(LogicalKeyboardKey.escape): () {
          if (vm.searchVisible) vm.closeSearch();
        },
      },
      child: Focus(autofocus: true, child: child),
    );
  }
}

Future<void> showGotoLineDialog(BuildContext context, MainViewModel vm) async {
  final content = vm.selectedContent;
  if (content == null) return;
  final total = '\n'.allMatches(content).length + 1;
  final line = await showDialog<int>(
    context: context,
    builder: (_) => _GotoLineDialog(total: total),
  );
  if (line == null) return;
  vm.requestScrollToLine((line - 1).clamp(0, total - 1));
}

class _GotoLineDialog extends StatefulWidget {
  final int total;
  const _GotoLineDialog({required this.total});

  @override
  State<_GotoLineDialog> createState() => _GotoLineDialogState();
}

class _GotoLineDialogState extends State<_GotoLineDialog> {
  final TextEditingController _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() {
    Navigator.of(context).pop(int.tryParse(_controller.text.trim()));
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('跳转到行'),
      content: TextField(
        controller: _controller,
        autofocus: true,
        keyboardType: TextInputType.number,
        decoration: InputDecoration(hintText: '1 - ${widget.total}'),
        onSubmitted: (_) => _submit(),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('取消'),
        ),
        FilledButton(onPressed: _submit, child: const Text('跳转')),
      ],
    );
  }
}
