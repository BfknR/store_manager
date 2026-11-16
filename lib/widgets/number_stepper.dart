import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// − / number / + control for whole numbers that can't go below 0.
/// The number can also be typed.
class NumberStepper extends StatefulWidget {
  const NumberStepper({
    super.key,
    required this.value,
    required this.onChanged,
  });

  final int value;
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
          onPressed: widget.value > 0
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
            onChanged: (text) => widget.onChanged(int.tryParse(text) ?? 0),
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
