import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// − / number / + control for whole numbers that can't go below [min].
/// The number can also be typed.
class NumberStepper extends StatefulWidget {
  const NumberStepper({
    super.key,
    required this.value,
    required this.onChanged,
    this.min = 0,
  });

  final int value;
  final int min;
  final Function(int) onChanged;

  @override
  State<NumberStepper> createState() => _NumberStepperState();
}

class _NumberStepperState extends State<NumberStepper> {
  late final TextEditingController controller = TextEditingController(
    text: "${widget.value}",
  );

  @override
  void didUpdateWidget(NumberStepper oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Keep the text in sync when − or + change the value.
    if (int.tryParse(controller.text) != widget.value &&
        !(controller.text.isEmpty && widget.value == 0)) {
      controller.text = "${widget.value}";
    }
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        IconButton.outlined(
          tooltip: "Decrease",
          icon: Icon(Icons.remove),
          onPressed: widget.value > widget.min
              ? () => widget.onChanged(widget.value - 1)
              : null,
        ),
        SizedBox(
          width: 64,
          child: TextField(
            controller: controller,
            textAlign: TextAlign.center,
            keyboardType: TextInputType.number,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            decoration: InputDecoration(
              isDense: true,
              border: InputBorder.none,
            ),
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            onChanged: (text) {
              final typed = int.tryParse(text) ?? widget.min;
              widget.onChanged(typed < widget.min ? widget.min : typed);
            },
          ),
        ),
        IconButton.outlined(
          tooltip: "Increase",
          icon: Icon(Icons.add),
          onPressed: () => widget.onChanged(widget.value + 1),
        ),
      ],
    );
  }
}
