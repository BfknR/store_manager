import 'package:flutter/material.dart';

import '../data/sample_data.dart';
import '../models/distributor.dart';
import '../styles/app_styles.dart';

/// A12 - DistributorsScreen: the companies the store orders from.
/// Adding or editing one opens a small form dialog.
class DistributorsScreen extends StatefulWidget {
  const DistributorsScreen({super.key});

  @override
  State<DistributorsScreen> createState() => _DistributorsScreenState();
}

class _DistributorsScreenState extends State<DistributorsScreen> {
  Future<void> openForm([Distributor? distributor]) async {
    await showDialog(
      context: context,
      builder: (context) => DistributorFormDialog(distributor: distributor),
    );
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final distributors = [...sampleDistributors]
      ..sort((a, b) => a.name.compareTo(b.name));
    return Scaffold(
      appBar: AppBar(title: Text("Distributors")),
      body: distributors.isEmpty
          ? Center(child: Text("No distributors yet"))
          : ListView(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 88),
              children: [
                for (final distributor in distributors)
                  Card(
                    margin: const EdgeInsets.only(bottom: 8),
                    clipBehavior: Clip.antiAlias,
                    child: ListTile(
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 4,
                      ),
                      leading: CircleAvatar(
                        backgroundColor: AppStyles.primary,
                        foregroundColor: AppStyles.background,
                        child: Text(distributor.name.substring(0, 1)),
                      ),
                      title: Text(
                        distributor.name,
                        style: AppStyles.cardTitle,
                      ),
                      subtitle: Text(contactLine(distributor)),
                      trailing: Text(orderCountText(distributor.id)),
                      onTap: () => openForm(distributor),
                    ),
                  ),
              ],
            ),
      floatingActionButton: FloatingActionButton(
        tooltip: "Add distributor",
        onPressed: () => openForm(),
        child: Icon(Icons.add),
      ),
    );
  }

  String contactLine(Distributor distributor) {
    final parts = [?distributor.email, ?distributor.phone];
    return parts.isEmpty ? "No contact details" : parts.join(" · ");
  }

  String orderCountText(String distributorId) {
    final count = sampleOrders
        .where((o) => o.distributorId == distributorId)
        .length;
    return count == 1 ? "1 order" : "$count orders";
  }
}

/// Name, email, phone and notes of a distributor. Delete is only offered
/// when it has no orders.
class DistributorFormDialog extends StatefulWidget {
  const DistributorFormDialog({super.key, this.distributor});

  final Distributor? distributor;

  @override
  State<DistributorFormDialog> createState() => _DistributorFormDialogState();
}

class _DistributorFormDialogState extends State<DistributorFormDialog> {
  final formKey = GlobalKey<FormState>();

  late final Distributor? original = widget.distributor;
  late final nameController = TextEditingController(text: original?.name);
  late final emailController = TextEditingController(text: original?.email);
  late final phoneController = TextEditingController(text: original?.phone);
  late final notesController = TextEditingController(text: original?.notes);

  @override
  void dispose() {
    nameController.dispose();
    emailController.dispose();
    phoneController.dispose();
    notesController.dispose();
    super.dispose();
  }

  String? optional(TextEditingController controller) {
    final text = controller.text.trim();
    return text.isEmpty ? null : text;
  }

  void save() {
    if (!formKey.currentState!.validate()) return;
    saveDistributor(
      Distributor(
        id: original?.id ?? "d${DateTime.now().millisecondsSinceEpoch}",
        name: nameController.text.trim(),
        email: optional(emailController),
        phone: optional(phoneController),
        notes: optional(notesController),
      ),
    );
    Navigator.pop(context);
  }

  void delete() {
    deleteDistributor(original!.id);
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text("Distributor deleted")));
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final canDelete = original != null && !distributorHasOrders(original!.id);
    return AlertDialog(
      title: Text(original == null ? "New distributor" : "Edit distributor"),
      content: SingleChildScrollView(
        child: Form(
          key: formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: nameController,
                decoration: InputDecoration(labelText: "Name *"),
                textCapitalization: TextCapitalization.words,
                validator: (value) =>
                    value == null || value.trim().isEmpty ? "Required" : null,
              ),
              TextFormField(
                controller: emailController,
                decoration: InputDecoration(labelText: "Email"),
                keyboardType: TextInputType.emailAddress,
                validator: (value) {
                  final text = value?.trim() ?? "";
                  if (text.isEmpty || text.contains("@")) return null;
                  return "Not a valid email";
                },
              ),
              TextFormField(
                controller: phoneController,
                decoration: InputDecoration(labelText: "Phone"),
                keyboardType: TextInputType.phone,
              ),
              TextFormField(
                controller: notesController,
                decoration: InputDecoration(labelText: "Notes"),
                textCapitalization: TextCapitalization.sentences,
                maxLines: 3,
                minLines: 1,
              ),
            ],
          ),
        ),
      ),
      actions: [
        if (canDelete)
          TextButton(
            style: TextButton.styleFrom(
              foregroundColor: Theme.of(context).colorScheme.error,
            ),
            onPressed: delete,
            child: Text("DELETE"),
          ),
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text("CANCEL"),
        ),
        FilledButton(onPressed: save, child: Text("SAVE")),
      ],
    );
  }
}
