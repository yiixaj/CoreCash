import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:intl/intl.dart';
import '../models/transaction.dart';

class ReportsScreen extends StatefulWidget {
  const ReportsScreen({super.key});

  @override
  State<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends State<ReportsScreen> {
  late Box transactionBox;
  String selectedPeriod = 'Mes'; // Día, Semana, Mes, Año

  @override
  void initState() {
    super.initState();
    transactionBox = Hive.box('transactions');
  }

  List<TransactionModel> getFilteredTransactions() {
    final now = DateTime.now();
    final items = transactionBox.values.cast<TransactionModel>().toList();

    return items.where((t) {
      switch (selectedPeriod) {
        case 'Día':
          return t.fecha.day == now.day &&
              t.fecha.month == now.month &&
              t.fecha.year == now.year;
        case 'Semana':
          return t.fecha.isAfter(now.subtract(const Duration(days: 7)));
        case 'Mes':
          return t.fecha.month == now.month && t.fecha.year == now.year;
        case 'Año':
          return t.fecha.year == now.year;
        default:
          return true;
      }
    }).toList();
  }

Map<String, double> getIncomeExpenseByDay() {
  final filtered = getFilteredTransactions();

  double ingresos = 0;
  double egresos = 0;

  for (var t in filtered) {
    if (t.tipo == 'ingreso') {
      ingresos += t.monto;
    } else {
      egresos += t.monto;
    }
  }

  return {
    'ingresos': ingresos,
    'egresos': egresos,
  };
}



  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    return Scaffold(
      appBar: AppBar(
        title: const Text('Reportes Financieros'),
        centerTitle: true,
        elevation: 0,
      ),
      body: ValueListenableBuilder(
        valueListenable: transactionBox.listenable(),
        builder: (context, box, _) {
          final stats = getIncomeExpenseByDay();
          final totalIngresos = stats['ingresos'] ?? 0;
          final totalEgresos = stats['egresos'] ?? 0;
          final balance = totalIngresos - totalEgresos;

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Selector de período
                _buildPeriodSelector(),
                
                const SizedBox(height: 20),

                // Resumen de números
                _buildSummaryCards(totalIngresos, totalEgresos, balance, isDark),

                const SizedBox(height: 30),

                // Gráfico de pastel
                _buildSectionTitle('Distribución', Icons.pie_chart_rounded),
                const SizedBox(height: 15),
                _buildPieChart(totalIngresos, totalEgresos),

                const SizedBox(height: 30),

                // Gráfico de barras (NUEVO)


                const SizedBox(height: 30),

                // Categorías más gastadas
                _buildTopCategories(isDark),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildSectionTitle(String title, IconData icon) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: Colors.blue.withOpacity(0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(icon, color: Colors.blue, size: 20),
        ),
        const SizedBox(width: 12),
        Text(
          title,
          style: const TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }

  Widget _buildPeriodSelector() {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        child: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: ['D', 'Semana', 'Mes', 'Año'].map((period) {
              final isSelected = selectedPeriod == period;
              return Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: ChoiceChip(
                  label: Text(period),
                  selected: isSelected,
                  onSelected: (selected) {
                    setState(() => selectedPeriod = period);
                  },
                  selectedColor: Colors.blue,
                  backgroundColor: Colors.grey.withOpacity(0.1),
                  labelStyle: TextStyle(
                    color: isSelected ? Colors.white : Colors.black87,
                    fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                  ),
                  elevation: isSelected ? 4 : 0,
                  pressElevation: 2,
                ),
              );
            }).toList(),
          ),
        ),
      ),
    );
  }

  Widget _buildSummaryCards(double ingresos, double egresos, double balance, bool isDark) {
    return Row(
      children: [
        Expanded(
          child: _summaryCard('Ingresos', ingresos, const Color(0xFF4CAF50), Icons.arrow_downward_rounded, isDark),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _summaryCard('Egresos', egresos, const Color(0xFFEF5350), Icons.arrow_upward_rounded, isDark),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _summaryCard('Balance', balance, balance >= 0 ? const Color(0xFF2196F3) : const Color(0xFFFF9800), 
              Icons.account_balance_wallet_rounded, isDark),
        ),
      ],
    );
  }

  Widget _summaryCard(String label, double value, Color color, IconData icon, bool isDark) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            color.withOpacity(0.1),
            color.withOpacity(0.05),
          ],
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: color.withOpacity(0.3),
          width: 1.5,
        ),
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: color.withOpacity(0.15),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: color, size: 24),
          ),
          const SizedBox(height: 8),
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              color: isDark ? Colors.grey[400] : Colors.grey[700],
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            '\$${value.toStringAsFixed(2)}',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

Widget _buildPieChart(double ingresos, double egresos) {
  final total = ingresos + egresos;

  if (total == 0) {
    return _buildEmptyChart('No hay datos para mostrar');
  }

  return Container(
    padding: const EdgeInsets.all(24),
    decoration: BoxDecoration(
      color: Theme.of(context).cardColor,
      borderRadius: BorderRadius.circular(24),
      boxShadow: [
        BoxShadow(
          color: Colors.black.withOpacity(0.05),
          blurRadius: 12,
          offset: const Offset(0, 4),
        ),
      ],
    ),
    child: Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        SizedBox(
          height: 240,
          child: Stack(
            alignment: Alignment.center,
            children: [
              PieChart(
                PieChartData(
                  sectionsSpace: 4,
                  centerSpaceRadius: 65,
                  sections: [
                    PieChartSectionData(
                      color: const Color(0xFF4CAF50),
                      value: ingresos,
                      radius: 60,
                      title:
                          '${(ingresos / total * 100).toStringAsFixed(1)}%\n\$${ingresos.toStringAsFixed(0)}',
                      titleStyle: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    PieChartSectionData(
                      color: const Color(0xFFEF5350),
                      value: egresos,
                      radius: 60,
                      title:
                          '${(egresos / total * 100).toStringAsFixed(1)}%\n\$${egresos.toStringAsFixed(0)}',
                      titleStyle: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
              ),

              // CENTRO DE LA DONA
              Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    "Balance",
                    style: TextStyle(
                      fontSize: 13,
                      color: Colors.grey[600],
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    "\$${(ingresos - egresos).toStringAsFixed(2)}",
                    style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),

        const SizedBox(height: 20),

        // LEYENDA (segura, sin errores)
        Wrap(
          spacing: 20,
          alignment: WrapAlignment.center,
          children: [
            _buildLegendItem('Ingresos', const Color(0xFF4CAF50), ingresos),
            _buildLegendItem('Egresos', const Color(0xFFEF5350), egresos),
          ],
        )
      ],
    ),
  );
}



  Widget _buildLegendItem(String label, Color color, double value) {
  return Row(
    mainAxisSize: MainAxisSize.min, // 👈 Esto evita el error
    children: [
      Container(
        width: 12,
        height: 12,
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(3),
        ),
      ),
      const SizedBox(width: 6),
      Text(
        label,
        style: TextStyle(
          fontSize: 12,
          color: Colors.grey[700],
          fontWeight: FontWeight.w500,
        ),
      ),
    ],
  );
}


  

  

  Widget _buildEmptyChart(String message) {
    return Container(
      height: 200,
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.grey.withOpacity(0.2)),
      ),
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.show_chart_rounded, size: 48, color: Colors.grey[400]),
            const SizedBox(height: 12),
            Text(
              message,
              style: TextStyle(color: Colors.grey[600], fontSize: 14),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTopCategories(bool isDark) {
    final filtered = getFilteredTransactions();
    Map<String, double> categoryTotals = {};

    for (var t in filtered) {
      if (t.tipo == 'egreso') {
        final cat = t.categoriaId.isEmpty ? 'Sin categoría' : t.categoriaId;
        categoryTotals[cat] = (categoryTotals[cat] ?? 0) + t.monto;
      }
    }

    final sorted = categoryTotals.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    if (sorted.isEmpty) {
      return Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: Theme.of(context).cardColor,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: Colors.grey.withOpacity(0.2)),
        ),
        child: Center(
          child: Text(
            'No hay gastos por categoría',
            style: TextStyle(color: Colors.grey[600]),
          ),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionTitle('Top Gastos por Categoría', Icons.category_rounded),
        const SizedBox(height: 15),
        ...sorted.take(5).map((entry) => Container(
          margin: const EdgeInsets.only(bottom: 12),
          decoration: BoxDecoration(
            color: Theme.of(context).cardColor,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.05),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: ListTile(
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            leading: Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    const Color(0xFFEF5350).withOpacity(0.2),
                    const Color(0xFFEF5350).withOpacity(0.1),
                  ],
                ),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(Icons.category_rounded, color: Color(0xFFEF5350), size: 24),
            ),
            title: Text(
              entry.key,
              style: const TextStyle(
                fontWeight: FontWeight.w600,
                fontSize: 15,
              ),
            ),
            trailing: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  '\$${entry.value.toStringAsFixed(2)}',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                    color: Color(0xFFEF5350),
                  ),
                ),
                Text(
                  '${((entry.value / sorted.map((e) => e.value).reduce((a, b) => a + b)) * 100).toStringAsFixed(1)}%',
                  style: TextStyle(
                    fontSize: 11,
                    color: Colors.grey[600],
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        )),
      ],
    );
  }
}