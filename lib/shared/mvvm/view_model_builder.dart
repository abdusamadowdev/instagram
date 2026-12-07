import 'package:flutter/widgets.dart';

/// ViewModel-ро месозад, ҳангоми тағйир View-ро аз нав мекашад ва дар охир `dispose` мекунад.
///
/// ```dart
/// ViewModelBuilder<HomeViewModel>(
///   create: HomeViewModel.new,
///   onReady: (vm) => vm.load(),
///   builder: (context, vm) => Text('${vm.posts.length}'),
/// )
/// ```
class ViewModelBuilder<T extends ChangeNotifier> extends StatefulWidget {
  const ViewModelBuilder({
    super.key,
    required this.create,
    required this.builder,
    this.onReady,
  });

  final T Function() create;
  final void Function(T viewModel)? onReady;
  final Widget Function(BuildContext context, T viewModel) builder;

  @override
  State<ViewModelBuilder<T>> createState() => _ViewModelBuilderState<T>();
}

class _ViewModelBuilderState<T extends ChangeNotifier>
    extends State<ViewModelBuilder<T>> {
  late final T _viewModel = widget.create();

  @override
  void initState() {
    super.initState();
    widget.onReady?.call(_viewModel);
  }

  @override
  void dispose() {
    _viewModel.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: _viewModel,
    builder: (context, _) => widget.builder(context, _viewModel),
  );
}
