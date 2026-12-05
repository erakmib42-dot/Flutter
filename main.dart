import 'package:flutter/material.dart';

// ================= НАПИТКИ =================

// общий класс напитка
// abstract - потому что просто "напиток" создавать нельзя, только кофе или чай
abstract class Drink {
  String name;
  double price;

  Drink(this.name, this.price);

  // у каждого напитка своё описание
  String getDescription();
}

class Coffee extends Drink {
  String? milk; // молока может не быть (например американо)

  Coffee(String name, double price, {this.milk}) : super(name, price);

  @override
  String getDescription() {
    String milkText = milk == null ? 'без молока' : 'молоко: $milk';
    return 'Кофе $name ($milkText) - $price тг';
  }
}

class Tea extends Drink {
  bool withSugar;

  Tea(String name, double price, this.withSugar) : super(name, price);

  @override
  String getDescription() {
    String sugarText = withSugar ? 'с сахаром' : 'без сахара';
    return 'Чай $name ($sugarText) - $price тг';
  }
}

// ================= ЗАКАЗ =================

class Order {
  String barista;
  String? promoCode; // промокода может и не быть

  // список спрятан (с нижним подчёркиванием), менять только через методы
  final List<Drink> _drinks = [];

  Order(this.barista, {this.promoCode});

  // добавить напиток в заказ
  void addDrink(Drink drink) {
    _drinks.add(drink);
  }

  // посмотреть напитки можно, но изменить нельзя (только для чтения)
  List<Drink> get drinks => List.unmodifiable(_drinks);

  // сумма без скидки
  double getTotal() {
    double total = 0;
    for (var drink in _drinks) {
      total += drink.price;
    }
    return total;
  }

  // скидка по промокоду
  double getDiscount() {
    // если промокода нет (null) - скидки нет
    if (promoCode == null) {
      return 0;
    }
    if (promoCode!.toUpperCase() == 'COFFEE10') {
      return getTotal() * 0.1; // скидка 10%
    }
    return 0; // промокод неправильный
  }

  double getFinalTotal() {
    return getTotal() - getDiscount();
  }

  // собираем чек в строку
  String getReceipt() {
    String receipt = '';
    receipt += '=== ЧЕК: Coffee Break ===\n';
    receipt += 'Бариста: $barista\n';

    for (int i = 0; i < _drinks.length; i++) {
      receipt += '${i + 1}. ${_drinks[i].getDescription()}\n';
    }

    receipt += 'Сумма: ${getTotal().toStringAsFixed(2)} тг\n';
    receipt += 'Промокод: ${promoCode ?? "нет"}\n';
    receipt += 'Скидка: ${getDiscount().toStringAsFixed(2)} тг\n';
    receipt += 'Итого: ${getFinalTotal().toStringAsFixed(2)} тг\n';
    receipt += '=========================\n';
    return receipt;
  }

  void printReceipt() {
    print(getReceipt());
  }
}

// ================= ОПЛАТА =================

// общий класс оплаты, у всех один метод pay(сумма)
abstract class Payment {
  String pay(double amount);
}

class CardPayment extends Payment {
  String cardNumber;

  CardPayment(this.cardNumber);

  @override
  String pay(double amount) {
    // показываем только последние 4 цифры карты
    String last4 = cardNumber.substring(cardNumber.length - 4);
    return 'Оплата картой **** $last4: ${amount.toStringAsFixed(2)} тг. Успешно!';
  }
}

class CashPayment extends Payment {
  double cashGiven; // сколько денег дал клиент

  CashPayment(this.cashGiven);

  @override
  String pay(double amount) {
    if (cashGiven < amount) {
      double notEnough = amount - cashGiven;
      return 'Не хватает денег! Нужно ещё ${notEnough.toStringAsFixed(2)} тг';
    }
    double change = cashGiven - amount;
    return 'Оплата наличными: ${amount.toStringAsFixed(2)} тг. '
        'Сдача: ${change.toStringAsFixed(2)} тг';
  }
}

// ================= MAIN =================

void main() {
  String output = '';

  // --- заказ 1: с промокодом, оплата картой ---
  Order order1 = Order('Нурбек', promoCode: 'COFFEE10');
  order1.addDrink(Coffee('Латте', 1300, milk: 'миндальное'));
  order1.addDrink(Coffee('Капучино', 1200.5, milk: 'обычное'));
  order1.addDrink(Tea('Зелёный', 800, false));

  // order1.drinks.add(...) - так не получится, будет ошибка,
  // потому что снаружи список только для чтения

  Payment payment1 = CardPayment('4400123412349012');

  order1.printReceipt();
  String result1 = payment1.pay(order1.getFinalTotal());
  print(result1);

  output += order1.getReceipt() + result1 + '\n\n';

  // --- заказ 2: без промокода, оплата наличными ---
  Order order2 = Order('Айгерим'); // промокода нет -> null
  order2.addDrink(Coffee('Американо', 900)); // без молока
  order2.addDrink(Tea('Чёрный', 700, true));

  Payment payment2 = CashPayment(2000);

  order2.printReceipt();
  String result2 = payment2.pay(order2.getFinalTotal());
  print(result2);

  output += order2.getReceipt() + result2;

  runApp(MyApp(text: output));
}

// ================= ЭКРАН =================

class MyApp extends StatelessWidget {
  final String text;

  const MyApp({super.key, required this.text});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Кофейня на классах',
      home: Scaffold(
        appBar: AppBar(title: const Text('Кофейня на классах')),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Text(
            text,
            style: const TextStyle(fontFamily: 'monospace', fontSize: 14),
          ),
        ),
      ),
    );
  }
}
