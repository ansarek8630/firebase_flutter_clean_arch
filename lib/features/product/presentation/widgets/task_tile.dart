// import 'package:flutter/material.dart';

// import '../../domain/entities/product_entity.dart';

// class TaskTile extends StatelessWidget {
//   final TaskEntity task;
//   final VoidCallback onToggle;
//   final VoidCallback onTap;
//   final VoidCallback onDelete;


//   const TaskTile({
//     super.key,
//     required this.task,
//     required this.onToggle,
//     required this.onTap,
//     required this.onDelete,
//   });

//   @override
//   Widget build(BuildContext context) {
//     final theme = Theme.of(context);
//     return ListTile(
//       leading: Checkbox(value: task.isDone, onChanged: (_) => onToggle()),
//       title: Text(
//         task.title,
//         style: task.isDone
//             ? TextStyle(
//                 decoration: TextDecoration.lineThrough,
//                 color: theme.disabledColor,
//               )
//             : null,
//       ),
//       subtitle: task.description.isEmpty
//           ? null
//           : Text(
//               task.description,
//               maxLines: 2,
//               overflow: TextOverflow.ellipsis,
//             ),
//       trailing: IconButton(
//         icon: const Icon(Icons.delete_outline),
//         tooltip: 'Delete',
//         onPressed: onDelete,
//       ),
//       onTap: onTap,
//     );
//   }
// }
