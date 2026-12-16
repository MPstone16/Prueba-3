import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';
import '../theme/app_theme.dart';

/// Caja neobrutalista: borde negro grueso y sombra dura desplazada.
class NeoBox extends StatelessWidget {
  const NeoBox({
    super.key,
    required this.child,
    this.color = AppColors.white,
    this.padding = const EdgeInsets.all(16),
    this.shadow = AppTheme.shadowOffset,
    this.borderColor = AppColors.ink,
  });

  final Widget child;
  final Color color;
  final EdgeInsetsGeometry padding;
  final double shadow;
  final Color borderColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(AppTheme.radius),
        border: Border.all(color: borderColor, width: AppTheme.borderWidth),
        boxShadow: shadow == 0
            ? null
            : [BoxShadow(color: AppColors.ink, offset: Offset(shadow, shadow))],
      ),
      child: child,
    );
  }
}

/// Botón neobrutalista que se "hunde" sobre su sombra al presionarlo.
class NeoButton extends StatefulWidget {
  const NeoButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.color = AppColors.signal,
    this.foreground = AppColors.ink,
    this.expand = true,
    this.compact = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final Color color;
  final Color foreground;
  final bool expand;
  final bool compact;

  @override
  State<NeoButton> createState() => _NeoButtonState();
}

class _NeoButtonState extends State<NeoButton> {
  bool _down = false;

  void _set(bool v) {
    if (_down != v) setState(() => _down = v);
  }

  @override
  Widget build(BuildContext context) {
    final enabled = widget.onPressed != null;
    final shadow = widget.compact ? 3.0 : AppTheme.shadowOffset;
    final offset = _down ? shadow : 0.0;
    final fg = enabled ? widget.foreground : AppColors.muted;

    final content = Row(
      mainAxisSize: widget.expand ? MainAxisSize.max : MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (widget.icon != null) ...[
          Icon(widget.icon, color: fg, size: widget.compact ? 18 : 22),
          const SizedBox(width: 8),
        ],
        Flexible(
          child: Text(
            widget.label,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: fg,
              fontWeight: FontWeight.w900,
              fontSize: widget.compact ? 13 : 16,
              letterSpacing: 0.3,
            ),
          ),
        ),
      ],
    );

    return Semantics(
      button: true,
      enabled: enabled,
      label: widget.label,
      excludeSemantics: true,
      onTap: widget.onPressed,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapDown: enabled ? (_) => _set(true) : null,
        onTapCancel: enabled ? () => _set(false) : null,
        onTapUp: enabled
            ? (_) {
                _set(false);
                widget.onPressed!();
              }
            : null,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 70),
          transform: Matrix4.translationValues(offset, offset, 0),
          padding: EdgeInsets.symmetric(
            horizontal: widget.compact ? 12 : 18,
            vertical: widget.compact ? 9 : 16,
          ),
          decoration: BoxDecoration(
            color: enabled ? widget.color : AppColors.soft,
            borderRadius: BorderRadius.circular(AppTheme.radius),
            border: Border.all(
              color: AppColors.ink,
              width: AppTheme.borderWidth,
            ),
            boxShadow: _down
                ? null
                : [
                    BoxShadow(
                      color: AppColors.ink,
                      offset: Offset(shadow, shadow),
                    ),
                  ],
          ),
          child: content,
        ),
      ),
    );
  }
}

/// Etiqueta pequeña con borde (estado, fuente del dato, etc.).
class NeoBadge extends StatelessWidget {
  const NeoBadge(
    this.text, {
    super.key,
    this.color = AppColors.signal,
    this.foreground = AppColors.ink,
    this.icon,
  });

  final String text;
  final Color color;
  final Color foreground;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(4),
        border: Border.all(color: AppColors.ink, width: 2),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 14, color: foreground),
            const SizedBox(width: 4),
          ],
          Text(
            text,
            style: TextStyle(
              color: foreground,
              fontWeight: FontWeight.w900,
              fontSize: 11,
              letterSpacing: 0.6,
            ),
          ),
        ],
      ),
    );
  }
}

/// Título de sección estilo "etiqueta de carga".
class NeoSectionTitle extends StatelessWidget {
  const NeoSectionTitle(this.text, {super.key, this.icon, this.trailing});

  final String text;
  final IconData? icon;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        if (icon != null) ...[Icon(icon, size: 20), const SizedBox(width: 6)],
        Expanded(
          child: Text(
            text.toUpperCase(),
            style: const TextStyle(
              fontWeight: FontWeight.w900,
              fontSize: 14,
              letterSpacing: 1.1,
            ),
          ),
        ),
        ?trailing,
      ],
    );
  }
}

/// Cabecera de la pantalla de cada rol con botón "Salir".
class NeoRoleHeader extends StatelessWidget {
  const NeoRoleHeader({
    super.key,
    required this.role,
    required this.subtitle,
    required this.icon,
    required this.color,
    required this.onExit,
  });

  final String role;
  final String subtitle;
  final IconData icon;
  final Color color;
  final VoidCallback onExit;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 14),
      decoration: BoxDecoration(
        color: color,
        border: const Border(
          bottom: BorderSide(color: AppColors.ink, width: AppTheme.borderWidth),
        ),
      ),
      child: Row(
        children: [
          NeoBox(
            padding: const EdgeInsets.all(8),
            shadow: 2,
            child: Icon(icon, size: 26),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  role,
                  style: const TextStyle(
                    fontWeight: FontWeight.w900,
                    fontSize: 20,
                    letterSpacing: 0.5,
                  ),
                ),
                Text(
                  subtitle,
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          NeoButton(
            label: 'Salir',
            icon: Icons.logout,
            onPressed: onExit,
            color: AppColors.white,
            expand: false,
            compact: true,
          ),
        ],
      ),
    );
  }
}

/// Mensaje informativo/error dentro de una caja.
class NeoNotice extends StatelessWidget {
  const NeoNotice({
    super.key,
    required this.title,
    required this.message,
    this.icon = Icons.info_outline,
    this.color = AppColors.signal,
    this.actions = const [],
  });

  final String title;
  final String message;
  final IconData icon;
  final Color color;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    return NeoBox(
      color: color,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 22),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    fontWeight: FontWeight.w900,
                    fontSize: 15,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            message,
            style: const TextStyle(fontWeight: FontWeight.w600, height: 1.35),
          ),
          if (actions.isNotEmpty) ...[
            const SizedBox(height: 12),
            Wrap(spacing: 10, runSpacing: 10, children: actions),
          ],
        ],
      ),
    );
  }
}
