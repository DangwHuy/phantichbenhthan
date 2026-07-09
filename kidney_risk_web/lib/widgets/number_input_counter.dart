import 'package:flutter/material.dart';

class NumberInputCounter extends StatefulWidget {
  final String label;
  final int value;
  final String unit;
  final Function(int) onChanged;
  final int min;
  final int max;
  final int step;

  const NumberInputCounter({
    super.key,
    required this.label,
    required this.value,
    required this.unit,
    required this.onChanged,
    this.min = 1,
    this.max = 300,
    this.step = 1,
  });

  @override
  State<NumberInputCounter> createState() => _NumberInputCounterState();
}

class _NumberInputCounterState extends State<NumberInputCounter> {
  late final TextEditingController _controller;
  late final FocusNode _focusNode;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.value.toString());
    _focusNode = FocusNode()..addListener(_submitWhenBlurred);
  }

  @override
  void didUpdateWidget(NumberInputCounter oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.value != widget.value &&
        _controller.text != widget.value.toString()) {
      _controller.text = widget.value.toString();
    }
  }

  void _submitWhenBlurred() {
    if (!_focusNode.hasFocus) {
      _submitValue();
    }
  }

  void _submitValue() {
    var parsed = int.tryParse(_controller.text);
    if (parsed == null) {
      _controller.text = widget.value.toString();
      return;
    }
    parsed = parsed.clamp(widget.min, widget.max);
    widget.onChanged(parsed);
    _controller.text = parsed.toString();
  }

  @override
  void dispose() {
    _focusNode.removeListener(_submitWhenBlurred);
    _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final canDecrease = widget.value > widget.min;
    final canIncrease = widget.value < widget.max;

    return Container(
      padding: const EdgeInsets.all(12),
      margin: const EdgeInsets.only(bottom: 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFD7F3F8)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            widget.label,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: Color(0xFF64748B),
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              _CounterButton(
                icon: Icons.remove_rounded,
                enabled: canDecrease,
                tooltip: 'Decrease ${widget.label}',
                onPressed: () => widget.onChanged(widget.value - widget.step),
              ),
              Expanded(
                child: TextField(
                  controller: _controller,
                  focusNode: _focusNode,
                  keyboardType: TextInputType.number,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF0F172A),
                  ),
                  decoration: InputDecoration(
                    border: InputBorder.none,
                    isDense: true,
                    contentPadding: EdgeInsets.zero,
                    suffixText: widget.unit,
                    suffixStyle: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF64748B),
                    ),
                  ),
                  onSubmitted: (_) => _submitValue(),
                ),
              ),
              _CounterButton(
                icon: Icons.add_rounded,
                enabled: canIncrease,
                tooltip: 'Increase ${widget.label}',
                onPressed: () => widget.onChanged(widget.value + widget.step),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _CounterButton extends StatelessWidget {
  final IconData icon;
  final bool enabled;
  final String tooltip;
  final VoidCallback onPressed;

  const _CounterButton({
    required this.icon,
    required this.enabled,
    required this.tooltip,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return IconButton.filledTonal(
      tooltip: tooltip,
      onPressed: enabled ? onPressed : null,
      icon: Icon(icon),
      style: IconButton.styleFrom(
        minimumSize: const Size(44, 44),
        backgroundColor: const Color(0xFFE6FFFB),
        foregroundColor: const Color(0xFF0891B2),
        disabledBackgroundColor: const Color(0xFFF1F5F9),
        disabledForegroundColor: const Color(0xFFCBD5E1),
      ),
    );
  }
}
