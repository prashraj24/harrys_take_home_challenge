import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_dimens.dart';
import '../../../../core/constants/app_strings.dart';

class ValueInputField extends StatefulWidget {
  const ValueInputField({
    required this.isElapsedTime,
    required this.valueText,
    required this.onChanged,
    super.key,
  });

  final bool isElapsedTime;
  final String valueText;
  final ValueChanged<String>? onChanged;

  @override
  State<ValueInputField> createState() => _ValueInputFieldState();
}

class _ValueInputFieldState extends State<ValueInputField> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.valueText);
  }

  @override
  void didUpdateWidget(covariant ValueInputField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.valueText != _controller.text) {
      _controller.text = widget.valueText;
      _controller.selection = TextSelection.collapsed(
        offset: widget.valueText.length,
      );
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: _controller,
      onChanged: widget.onChanged,
      enabled: widget.onChanged != null,
      keyboardType: widget.isElapsedTime
          ? TextInputType.datetime
          : TextInputType.number,
      style: const TextStyle(color: AppColors.textPrimary),
      decoration: InputDecoration(
        hintText: widget.isElapsedTime
            ? AppStrings.valueHintTime
            : AppStrings.valueHintReps,
        hintStyle: const TextStyle(color: AppColors.textDisabled),
        filled: true,
        fillColor: AppColors.surface,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppDimens.radiusMd),
          borderSide: BorderSide.none,
        ),
      ),
    );
  }
}
