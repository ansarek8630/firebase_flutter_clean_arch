// import 'package:flutter/material.dart';
// import 'package:flutter_riverpod/flutter_riverpod.dart';
// import 'package:go_router/go_router.dart';

// import 'package:firebase_flutter_clean_arch/core/utils/validators.dart';
// import '../../domain/entities/product_entity.dart';
// import '../providers/task_actions_notifier.dart';

// class TaskFormPage extends ConsumerStatefulWidget {
//   final ProductEntity? task;
//   const TaskFormPage({super.key, this.task});

//   @override
//   ConsumerState<TaskFormPage> createState() => _TaskFormPageState();
// }

// class _TaskFormPageState extends ConsumerState<TaskFormPage> {
//   final _formKey = GlobalKey<FormState>();
//   late final TextEditingController _titleController;
//   late final TextEditingController _descriptionController;

//   bool get _isEdit => widget.task != null;

//   @override
//   void initState() {
//     super.initState();
//     _titleController = TextEditingController(text: widget.task?.name);
//     _descriptionController =
//         TextEditingController(text: widget.task?.description);
//   }

//   @override
//   void dispose() {
//     _titleController.dispose();
//     _descriptionController.dispose();
//     super.dispose();
//   }

//   Future<void> _submit() async {
//     if (!_formKey.currentState!.validate()) return;

//     final notifier = ref.read(taskActionsProvider.notifier);
//     final title = _titleController.text.trim();
//     final description = _descriptionController.text.trim();

//     final success = _isEdit
//         ? await notifier.edit(
//             widget.task!.copyWith(title: title, description: description),
//           )
//         : await notifier.add(title: title, description: description);

//     if (success && mounted) context.pop();
//   }

//   @override
//   Widget build(BuildContext context) {
//     final isLoading = ref.watch(taskActionsProvider).isLoading;

//     ref.listen(taskActionsProvider, (_, next) {
//       if (next.hasError && !next.isLoading) {
//         ScaffoldMessenger.of(context)
//             .showSnackBar(SnackBar(content: Text('${next.error}')));
//       }
//     });

//     return Scaffold(
//       appBar: AppBar(title: Text(_isEdit ? 'Edit task' : 'New task')),
//       body: SafeArea(
//         child: SingleChildScrollView(
//           padding: const EdgeInsets.all(24),
//           child: Form(
//             key: _formKey,
//             autovalidateMode: AutovalidateMode.onUserInteraction,
//             child: Column(
//               children: [
//                 TextFormField(
//                   controller: _titleController,
//                   maxLength: 80,
//                   textInputAction: TextInputAction.next,
//                   decoration: const InputDecoration(
//                     labelText: 'Title',
//                     border: OutlineInputBorder(),
//                   ),
//                   validator: (v) => Validators.required(v, field: 'Title'),
//                 ),
//                 const SizedBox(height: 8),
//                 TextFormField(
//                   controller: _descriptionController,
//                   maxLines: 4,
//                   decoration: const InputDecoration(
//                     labelText: 'Description (optional)',
//                     alignLabelWithHint: true,
//                     border: OutlineInputBorder(),
//                   ),
//                 ),
//                 const SizedBox(height: 24),
//                 SizedBox(
//                   width: double.infinity,
//                   height: 48,
//                   child: FilledButton(
//                     onPressed: isLoading ? null : _submit,
//                     child: isLoading
//                         ? const SizedBox(
//                             height: 20,
//                             width: 20,
//                             child: CircularProgressIndicator(strokeWidth: 2),
//                           )
//                         : Text(_isEdit ? 'Save changes' : 'Add task'),
//                   ),
//                 ),
//               ],
//             ),
//           ),
//         ),
//       ),
//     );
//   }
// }
