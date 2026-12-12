import 'package:flutter/material.dart';

import 'tea_design.dart';

class TeaSplash extends StatelessWidget {
  const TeaSplash({super.key});
  @override
  Widget build(BuildContext context) => const Scaffold(
    body: SafeArea(
      child: Center(
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 32, vertical: 28),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Spacer(flex: 4),
              Icon(Icons.eco_rounded, size: 34, color: Color(0xffc9a75d)),
              SizedBox(height: 10),
              Wordmark(size: 46),
              Spacer(flex: 5),
              Text(
                'Mengelola penjualan, stok, produksi,\ndan keuangan Tea Time.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 12.5,
                  height: 1.5,
                  color: Tea.brownSoft,
                ),
              ),
              Spacer(flex: 3),
              SizedBox(
                width: 92,
                child: LinearProgressIndicator(
                  minHeight: 4,
                  color: Tea.yellow,
                  backgroundColor: Tea.sand,
                  borderRadius: BorderRadius.all(Radius.circular(4)),
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}
