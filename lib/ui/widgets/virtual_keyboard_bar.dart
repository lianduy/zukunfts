import 'package:flutter/material.dart';
import 'package:xterm/xterm.dart';

class VirtualKeyboardBar extends StatefulWidget {
  final Terminal terminal;

  const VirtualKeyboardBar({super.key, required this.terminal});

  @override
  State<VirtualKeyboardBar> createState() => _VirtualKeyboardBarState();
}

class _VirtualKeyboardBarState extends State<VirtualKeyboardBar> {
  bool _ctrl = false;
  bool _alt = false;

  void _sendEscape(String sequence) {
    widget.terminal.textInput(sequence);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      color: theme.colorScheme.surface,
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: [
            _ToggleButton(
              label: 'Ctrl',
              active: _ctrl,
              onTap: () => setState(() => _ctrl = !_ctrl),
            ),
            _ToggleButton(
              label: 'Alt',
              active: _alt,
              onTap: () => setState(() => _alt = !_alt),
            ),
            _KeyButton(label: 'Esc', onTap: () => _sendEscape('\x1b')),
            _KeyButton(label: 'Tab', onTap: () => _sendEscape('\t')),
            const SizedBox(width: 8),
            _KeyButton(label: '↑', onTap: () => _sendEscape('\x1b[A')),
            _KeyButton(label: '↓', onTap: () => _sendEscape('\x1b[B')),
            _KeyButton(label: '←', onTap: () => _sendEscape('\x1b[D')),
            _KeyButton(label: '→', onTap: () => _sendEscape('\x1b[C')),
            const SizedBox(width: 8),
            _KeyButton(
              label: 'Home',
              onTap: () => _sendEscape('\x1b[H'),
            ),
            _KeyButton(
              label: 'End',
              onTap: () => _sendEscape('\x1b[F'),
            ),
            _KeyButton(
              label: 'PgUp',
              onTap: () => _sendEscape('\x1b[5~'),
            ),
            _KeyButton(
              label: 'PgDn',
              onTap: () => _sendEscape('\x1b[6~'),
            ),
            const SizedBox(width: 8),
            _KeyButton(
              label: 'C-c',
              onTap: () => widget.terminal.textInput(String.fromCharCode(3)),
            ),
            _KeyButton(
              label: 'C-d',
              onTap: () => widget.terminal.textInput(String.fromCharCode(4)),
            ),
            _KeyButton(
              label: 'C-z',
              onTap: () => widget.terminal.textInput(String.fromCharCode(26)),
            ),
          ],
        ),
      ),
    );
  }
}

class _ToggleButton extends StatelessWidget {
  final String label;
  final bool active;
  final VoidCallback onTap;

  const _ToggleButton({
    required this.label,
    required this.active,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 2),
      child: Material(
        color: active
            ? Theme.of(context).colorScheme.primary
            : Theme.of(context).colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(4),
        child: InkWell(
          borderRadius: BorderRadius.circular(4),
          onTap: onTap,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            child: Text(
              label,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: active ? Colors.black : null,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _KeyButton extends StatelessWidget {
  final String label;
  final VoidCallback onTap;

  const _KeyButton({required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 2),
      child: Material(
        color: Theme.of(context).colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(4),
        child: InkWell(
          borderRadius: BorderRadius.circular(4),
          onTap: onTap,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            child: Text(
              label,
              style: const TextStyle(fontSize: 12),
            ),
          ),
        ),
      ),
    );
  }
}
