import 'package:flutter/material.dart';

import 'tea_design.dart';

const _diameter = 54.0;
const _top = 24.0;

class WorkspaceDock extends StatelessWidget {
  const WorkspaceDock({
    super.key,
    required this.items,
    required this.selected,
    required this.onSelect,
  });

  final List<(String, IconData)> items;
  final int selected;
  final ValueChanged<String> onSelect;

  @override
  Widget build(BuildContext context) {
    final cashier = items.indexWhere((item) => item.$1 == 'Kasir');
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 2, 12, 8),
        child: Center(
          heightFactor: 1,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: Stack(
              children: [
                Positioned.fill(
                  top: _top,
                  child: PhysicalShape(
                    clipper: _DockOutline(cashier, items.length),
                    elevation: 5,
                    shadowColor: const Color(0x40503729),
                    color: Colors.white,
                    child: const SizedBox.expand(),
                  ),
                ),
                Material(
                  type: MaterialType.transparency,
                  child: Row(
                    children: [
                      for (final (i, item) in items.indexed)
                        Expanded(
                          child: Semantics(
                            button: true,
                            selected: i == selected,
                            child: InkWell(
                              borderRadius: Tea.radiusLarge,
                              onTap: () => onSelect(item.$1),
                              child: Padding(
                                padding: const EdgeInsets.only(bottom: 8),
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    SizedBox(
                                      height: _diameter + 4,
                                      child: i == cashier
                                          ? Align(
                                              alignment: Alignment.topCenter,
                                              child: Container(
                                                width: _diameter,
                                                height: _diameter,
                                                decoration: BoxDecoration(
                                                  shape: BoxShape.circle,
                                                  color: const Color(
                                                    0xFFE5A93B,
                                                  ),
                                                  border: Border.all(
                                                    color: Colors.white,
                                                    width: 4,
                                                  ),
                                                ),
                                                child: const Icon(
                                                  Icons.point_of_sale,
                                                  color: Colors.white,
                                                ),
                                              ),
                                            )
                                          : Align(
                                              alignment: Alignment.bottomCenter,
                                              child: DecoratedBox(
                                                decoration: BoxDecoration(
                                                  color: i == selected
                                                      ? Tea.sand
                                                      : Colors.transparent,
                                                  borderRadius: Tea.radiusLarge,
                                                ),
                                                child: Padding(
                                                  padding:
                                                      const EdgeInsets.symmetric(
                                                        horizontal: 8,
                                                        vertical: 2,
                                                      ),
                                                  child: Icon(
                                                    item.$2,
                                                    size: 21,
                                                    color: Tea.brown,
                                                  ),
                                                ),
                                              ),
                                            ),
                                    ),
                                    Text(
                                      item.$1,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        fontSize: 11,
                                        color: Tea.brown,
                                        fontWeight: i == selected
                                            ? FontWeight.w800
                                            : FontWeight.w500,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _DockOutline extends CustomClipper<Path> {
  const _DockOutline(this.cashier, this.count);

  final int cashier;
  final int count;

  @override
  Path getClip(Size size) {
    final bounds = Offset.zero & size;
    final rounded = Path()
      ..addRRect(RRect.fromRectAndRadius(bounds, const Radius.circular(22)));
    if (cashier < 0) return rounded;
    final guest = Rect.fromCircle(
      center: Offset(
        size.width * (cashier + 0.5) / count,
        _diameter / 2 - _top,
      ),
      radius: _diameter / 2 + 3,
    );
    return Path.combine(
      PathOperation.intersect,
      rounded,
      const CircularNotchedRectangle().getOuterPath(bounds, guest),
    );
  }

  @override
  bool shouldReclip(_DockOutline oldClipper) =>
      oldClipper.cashier != cashier || oldClipper.count != count;
}
