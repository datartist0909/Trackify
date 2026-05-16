import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/subscription.dart';
import '../providers/subscription_provider.dart';
import '../utils/formatters.dart';
import '../utils/theme.dart';

class EditSubscriptionScreen extends StatefulWidget {
  final Subscription subscription;

  const EditSubscriptionScreen({super.key, required this.subscription});

  @override
  State<EditSubscriptionScreen> createState() =>
      _EditSubscriptionScreenState();
}

class _EditSubscriptionScreenState extends State<EditSubscriptionScreen> {
  final _formKey = GlobalKey<FormState>();

  late TextEditingController _nameCtrl;
  late TextEditingController _costCtrl;
  late TextEditingController _noteCtrl;

  late BillingCycle _cycle;
  late String _category;
  late DateTime _renewalDate;

  @override
  void initState() {
    super.initState();

    final sub = widget.subscription;

    _nameCtrl = TextEditingController(text: sub.name);
    _costCtrl = TextEditingController(text: sub.cost.toString());
    _noteCtrl = TextEditingController(text: sub.note ?? "");

    _cycle = sub.billingCycle;
    _category = sub.category;
    _renewalDate = sub.nextRenewalDate;
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _costCtrl.dispose();
    _noteCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _renewalDate,
      firstDate: DateTime.now().subtract(const Duration(days: 365)),
      lastDate: DateTime.now().add(const Duration(days: 365 * 5)),
    );

    if (picked != null) {
      setState(() => _renewalDate = picked);
    }
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    final updated = widget.subscription.copyWith(
      name: _nameCtrl.text,
      cost: double.parse(_costCtrl.text),
      billingCycle: _cycle,
      nextRenewalDate: _renewalDate,
      category: _category,
      note: _noteCtrl.text,
    );

    context.read<SubscriptionProvider>().updateSubscription(updated);

    Navigator.pop(context);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text("${updated.name} updated")),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Edit Subscription"),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
          children: [
            // Name
            TextFormField(
              controller: _nameCtrl,
              decoration: const InputDecoration(
                labelText: 'Name',
              ),
              validator: (v) =>
              v == null || v.isEmpty ? 'Enter name' : null,
            ),

            const SizedBox(height: 14),

            // Cost
            TextFormField(
              controller: _costCtrl,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              decoration: InputDecoration(
                labelText: 'Cost',
                prefixText: '${Formatters.currencySymbol} ',
              ),
              validator: (v) {
                if (v == null || v.isEmpty) return 'Enter cost';
                if (double.tryParse(v) == null) return 'Invalid number';
                return null;
              },
            ),

            const SizedBox(height: 18),

            // Billing cycle
            const Text("Billing cycle"),
            const SizedBox(height: 8),

            Wrap(
              spacing: 8,
              children: BillingCycle.values.map((c) {
                final selected = c == _cycle;

                return ChoiceChip(
                  label: Text(c.label),
                  selected: selected,
                  onSelected: (_) => setState(() => _cycle = c),
                  selectedColor: AppColors.primary.withOpacity(0.2),
                );
              }).toList(),
            ),

            const SizedBox(height: 18),

            // Category
            const Text("Category"),
            const SizedBox(height: 8),

            DropdownButtonFormField<String>(
              value: _category,
              items: Categories.defaults
                  .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                  .toList(),
              onChanged: (v) => setState(() => _category = v!),
            ),

            const SizedBox(height: 18),

            // Date
            const Text("Next renewal date"),
            const SizedBox(height: 8),

            InkWell(
              onTap: _pickDate,
              child: Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.divider),
                ),
                child: Text(
                  Formatters.shortDate(_renewalDate),
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
              ),
            ),

            const SizedBox(height: 18),

            // Note
            TextFormField(
              controller: _noteCtrl,
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: 'Note',
              ),
            ),

            const SizedBox(height: 30),

            ElevatedButton(
              onPressed: _save,
              child: const Text("Save Changes"),
            ),
          ],
        ),
      ),
    );
  }
}