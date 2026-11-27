import 'package:flutter/material.dart';

void main() {
  // ===== данные о покупке =====
  String cafeName = 'Coffee Break';
  String barista = 'Нурбек';
  int cupsCount = 2;
  double pricePerCup = 1200.5;
  List<String> extras = ['карамель', 'миндальное молоко'];
  int extraPrice = 150; // цена одной добавки
  bool hasLoyaltyCard = true;

  // меню кофейни (нужно для where)
  Map<String, double> menu = {
    'Американо': 900,
    'Капучино': 1200.5,
    'Латте': 1300,
    'Раф': 1500,
    'Эспрессо': 700,
  };

  // сюда будем собирать весь чек
  String receipt = '';

  receipt += '=== ЧЕК: $cafeName ===\n';
  receipt += 'Бариста: $barista\n';
  receipt += 'Количество чашек: $cupsCount\n';
  receipt += 'Цена за чашку: $pricePerCup тг\n';

  // ===== 1. цикл for =====
  // считаем сумму за все чашки и выводим каждую
  double total = 0;
  for (int i = 1; i <= cupsCount; i++) {
    receipt += 'Чашка $i: $pricePerCup тг\n';
    total = total + pricePerCup;
  }

  // ===== 2. forEach =====
  // выводим все добавки и прибавляем их цену
  receipt += 'Добавки: $extras\n';
  extras.forEach((extra) {
    receipt += '  - $extra (+$extraPrice тг)\n';
    total = total + extraPrice;
  });

  receipt += 'Карта лояльности: $hasLoyaltyCard\n';
  receipt += 'Сумма без скидки: ${total.toStringAsFixed(2)} тг\n';

  // ===== 3. анонимная функция =====
  // если есть карта лояльности, даём скидку 10%
  var applyDiscount = (double sum) {
    if (hasLoyaltyCard) {
      return sum * 0.9;
    }
    return sum;
  };

  double finalTotal = applyDiscount(total);
  receipt += 'Итого со скидкой: ${finalTotal.toStringAsFixed(2)} тг\n';

  // ===== 4. where =====
  // находим напитки дешевле 1200 тг, чтобы предложить их в следующий раз
  var cheapDrinks = menu.keys.where((drink) => menu[drink]! < 1200);

  receipt += '-------------------------\n';
  receipt += 'Попробуйте в след. раз (до 1200 тг):\n';
  cheapDrinks.forEach((drink) {
    receipt += '  * $drink - ${menu[drink]} тг\n';
  });

  // ===== 5. цикл while =====
  // обратный отсчёт до готовности заказа
  int minutes = 3;
  receipt += '-------------------------\n';
  while (minutes > 0) {
    receipt += 'Заказ будет готов через $minutes мин...\n';
    minutes--;
  }
  receipt += 'Заказ готов! Спасибо за покупку :)\n';
  receipt += '=========================';

  // вывод в консоль
  print(receipt);

  // запуск приложения
  runApp(MyApp(receipt: receipt));
}

class MyApp extends StatelessWidget {
  final String receipt;

  const MyApp({super.key, required this.receipt});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Электронный чек',
      home: Scaffold(
        appBar: AppBar(title: const Text('Электронный чек')),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Text(
            receipt,
            style: const TextStyle(fontFamily: 'monospace', fontSize: 15),
          ),
        ),
      ),
    );
  }
}
