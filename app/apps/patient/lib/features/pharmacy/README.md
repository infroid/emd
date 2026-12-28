# pharmacy

What runs out first, and how does the next pack get here? The stock at home, the cart, the choice of a pharmacy, the payment, and every order.

- Data: `refillsProvider`, `ordersProvider`, `quoteProvider` (what the medicines cost at each pharmacy, 30 minutes), `deliveryAddressesProvider`. How much is left is only known on the phone: `stockProvider`.
- `checkout_controller.dart` is the only place that orders and pays. One order has one key. When no answer came, only the same question is asked again, and "nothing was charged" is said when the server said so.
- The order lives in `checkoutProvider` until it is known how it ended, also when the page was left.
- After an order the cart and the payment are gone: `widgets/leave_order.dart`.
- Ways to pay and the wait for a bank are in `shared/pay_ways.dart`, a switch to a generic in `shared/switch_sheet.dart`.
