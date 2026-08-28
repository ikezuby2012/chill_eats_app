// import 'package:flutter/material.dart';
// import 'package:uber_eats/core/theme/app_theme.dart';
//
// enum _FulfillmentMode { delivery, pickup }
//
// enum _DeliverySpeed { priority, standard, schedule }
//
// class CheckoutOrderScreen extends StatefulWidget {
//   const CheckoutOrderScreen({super.key});
//
//   @override
//   State<CheckoutOrderScreen> createState() => _CheckoutOrderScreenState();
// }
//
// class _CheckoutOrderScreenState extends State<CheckoutOrderScreen> {
//   _FulfillmentMode _mode = _FulfillmentMode.delivery;
//   _DeliverySpeed _speed = _DeliverySpeed.standard;
//
//   static const _orderItems = [
//     _OrderItem(
//       imageUrl:
//           'https://images.pexels.com/photos/1556688/pexels-photo-1556688.jpeg?auto=compress&cs=tinysrgb&w=200',
//       name: 'Cantina Crispy Chicken',
//       description: '6 Wings · Ranch Dip',
//       price: 4500,
//       quantity: 1,
//     ),
//     _OrderItem(
//       imageUrl:
//           'https://images.pexels.com/photos/1583884/pexels-photo-1583884.jpeg?auto=compress&cs=tinysrgb&w=200',
//       name: 'Spicy Cheesy Double',
//       description: 'Medium · Fries',
//       price: 3200,
//       quantity: 1,
//     ),
//     _OrderItem(
//       imageUrl:
//           'https://images.pexels.com/photos/3625372/pexels-photo-3625372.jpeg?auto=compress&cs=tinysrgb&w=200',
//       name: 'Mango Freeze',
//       description: 'Medium',
//       price: 2200,
//       quantity: 1,
//     ),
//   ];
//
//   static const int _subtotal = 9900;
//   static const int _deliveryFee = 800;
//   static const int _serviceFee = 300;
//   static const int _promoDiscount = 2000;
//   static const int _total = 9000;
//
//   @override
//   Widget build(BuildContext context) {
//     final isDark = Theme.of(context).brightness == Brightness.dark;
//     final bg = isDark ? AppColors.darkBg : AppColors.lightBg;
//     final surface = isDark ? AppColors.darkSurface : AppColors.lightSurface;
//     final textPrimary = isDark ? AppColors.primaryDark : AppColors.textDark;
//     final textSecondary = isDark ? AppColors.textDark : AppColors.textGreyLight;
//     final border = isDark ? AppColors.darkBorder : AppColors.lightBorder;
//
//     return Scaffold(
//       backgroundColor: bg,
//       appBar: AppBar(
//         backgroundColor: isDark ? AppColors.darkSurface : Colors.white,
//         elevation: 0,
//         scrolledUnderElevation: 0,
//         leading: IconButton(
//           icon: Icon(Icons.arrow_back, color: textPrimary),
//           onPressed: () => Navigator.of(context).maybePop(),
//         ),
//         title: Text(
//           'Checkout',
//           style: TextStyle(
//             color: textPrimary,
//             fontSize: 18,
//             fontWeight: FontWeight.w700,
//           ),
//         ),
//         centerTitle: false,
//       ),
//       body: ListView(
//         padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
//         children: [
//           _FulfillmentToggle(
//             selected: _mode,
//             onChanged: (v) => setState(() => _mode = v),
//             surface: surface,
//             border: border,
//           ),
//           const SizedBox(height: 12),
//           _SectionCard(
//             isDark: isDark,
//             surface: surface,
//             border: border,
//             child: Column(
//               children: [
//                 _InfoRow(
//                   icon: Icons.location_on,
//                   iconColor: AppColors.primary,
//                   title: '14 Admiralty Way, Lekki Phase 1',
//                   subtitle: 'Lekki, Lagos, Nigeria',
//                   textPrimary: textPrimary,
//                   textSecondary: textSecondary,
//                 ),
//                 Divider(color: border, height: 1),
//                 _InfoRow(
//                   icon: Icons.chat_bubble_outline,
//                   iconColor: textSecondary,
//                   title: 'Meet at the door',
//                   subtitle: 'Add delivery note',
//                   subtitleColor: AppColors.primary,
//                   textPrimary: textPrimary,
//                   textSecondary: textSecondary,
//                 ),
//               ],
//             ),
//           ),
//           const SizedBox(height: 12),
//           _SectionCard(
//             isDark: isDark,
//             surface: surface,
//             border: border,
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 Row(
//                   mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                   children: [
//                     Text(
//                       'Delivery time',
//                       style: TextStyle(
//                         fontSize: 15,
//                         fontWeight: FontWeight.w600,
//                         color: textPrimary,
//                       ),
//                     ),
//                     Row(
//                       children: [
//                         Text(
//                           '25–35 min',
//                           style: TextStyle(fontSize: 14, color: textSecondary),
//                         ),
//                         const SizedBox(width: 4),
//                         Icon(
//                           Icons.info_outline,
//                           size: 15,
//                           color: textSecondary,
//                         ),
//                       ],
//                     ),
//                   ],
//                 ),
//                 const SizedBox(height: 12),
//                 _DeliveryOption(
//                   speed: _DeliverySpeed.priority,
//                   selected: _speed,
//                   onTap: () => setState(() => _speed = _DeliverySpeed.priority),
//                   icon: Icons.bolt,
//                   iconBg: AppColors.lightCard,
//                   iconColor: AppColors.primary,
//                   title: 'Priority',
//                   subtitle: 'Delivered directly to you',
//                   badge: '+ \u20a69300',
//                   textPrimary: textPrimary,
//                   textSecondary: textSecondary,
//                   border: border,
//                   isDark: isDark,
//                 ),
//                 const SizedBox(height: 8),
//                 _DeliveryOption(
//                   speed: _DeliverySpeed.standard,
//                   selected: _speed,
//                   onTap: () => setState(() => _speed = _DeliverySpeed.standard),
//                   icon: Icons.access_time_outlined,
//                   iconBg: isDark ? AppColors.darkCard : const Color(0xFFF0F0F0),
//                   iconColor: textSecondary,
//                   title: 'Standard',
//                   subtitle: 'Best balance of speed and fee',
//                   textPrimary: textPrimary,
//                   textSecondary: textSecondary,
//                   border: border,
//                   isDark: isDark,
//                 ),
//                 const SizedBox(height: 8),
//                 _DeliveryOption(
//                   speed: _DeliverySpeed.schedule,
//                   selected: _speed,
//                   onTap: () => setState(() => _speed = _DeliverySpeed.schedule),
//                   icon: Icons.calendar_today_outlined,
//                   iconBg: isDark ? AppColors.darkCard : const Color(0xFFF0F0F0),
//                   iconColor: textSecondary,
//                   title: 'Schedule',
//                   subtitle: 'Choose a time that works for you',
//                   textPrimary: textPrimary,
//                   textSecondary: textSecondary,
//                   border: border,
//                   isDark: isDark,
//                 ),
//               ],
//             ),
//           ),
//           const SizedBox(height: 12),
//           _SectionCard(
//             isDark: isDark,
//             surface: surface,
//             border: border,
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 Row(
//                   mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                   children: [
//                     Text(
//                       'Your order',
//                       style: TextStyle(
//                         fontSize: 15,
//                         fontWeight: FontWeight.w600,
//                         color: textPrimary,
//                       ),
//                     ),
//                     GestureDetector(
//                       onTap: () {},
//                       child: const Text(
//                         'See menu',
//                         style: TextStyle(
//                           fontSize: 14,
//                           fontWeight: FontWeight.w600,
//                           color: AppColors.primary,
//                         ),
//                       ),
//                     ),
//                   ],
//                 ),
//                 const SizedBox(height: 12),
//                 ..._orderItems.map(
//                   (item) => Padding(
//                     padding: const EdgeInsets.only(bottom: 12),
//                     child: _OrderItemRow(
//                       item: item,
//                       textPrimary: textPrimary,
//                       textSecondary: textSecondary,
//                     ),
//                   ),
//                 ),
//                 GestureDetector(
//                   onTap: () {},
//                   child: const Row(
//                     children: [
//                       Icon(Icons.add, color: AppColors.primary, size: 18),
//                       SizedBox(width: 4),
//                       Text(
//                         'Add more items',
//                         style: TextStyle(
//                           fontSize: 14,
//                           fontWeight: FontWeight.w600,
//                           color: AppColors.primary,
//                         ),
//                       ),
//                     ],
//                   ),
//                 ),
//               ],
//             ),
//           ),
//           const SizedBox(height: 12),
//           _SectionCard(
//             isDark: isDark,
//             surface: surface,
//             border: border,
//             child: Column(
//               children: [
//                 _ActionRow(
//                   icon: Icons.credit_card_outlined,
//                   iconColor: textSecondary,
//                   title: 'Payment method',
//                   subtitle: 'Visa \u2022\u2022\u2022\u2022 4242',
//                   actionLabel: 'Change',
//                   onTap: () {},
//                   textPrimary: textPrimary,
//                   textSecondary: textSecondary,
//                 ),
//                 Divider(color: border, height: 1),
//                 _ActionRow(
//                   icon: Icons.sell_outlined,
//                   iconColor: AppColors.primary,
//                   title: 'Promo code',
//                   subtitle: 'CHILLEATS25 applied',
//                   subtitleColor: AppColors.primary,
//                   trailingWidget: Row(
//                     mainAxisSize: MainAxisSize.min,
//                     children: [
//                       const Icon(
//                         Icons.check_circle,
//                         color: AppColors.primary,
//                         size: 20,
//                       ),
//                       const SizedBox(width: 4),
//                       Icon(Icons.chevron_right, color: textSecondary, size: 18),
//                     ],
//                   ),
//                   onTap: () {},
//                   textPrimary: textPrimary,
//                   textSecondary: textSecondary,
//                 ),
//               ],
//             ),
//           ),
//           const SizedBox(height: 12),
//           _SectionCard(
//             isDark: isDark,
//             surface: surface,
//             border: border,
//             child: Column(
//               children: [
//                 _FeeRow(
//                   label: 'Subtotal',
//                   amount: '\u20a6${_formatAmount(_subtotal)}',
//                   textPrimary: textPrimary,
//                   textSecondary: textSecondary,
//                 ),
//                 const SizedBox(height: 10),
//                 _FeeRow(
//                   label: 'Delivery fee',
//                   amount: '\u20a6${_formatAmount(_deliveryFee)}',
//                   showInfo: true,
//                   textPrimary: textPrimary,
//                   textSecondary: textSecondary,
//                 ),
//                 const SizedBox(height: 10),
//                 _FeeRow(
//                   label: 'Service fee',
//                   amount: '\u20a6${_formatAmount(_serviceFee)}',
//                   showInfo: true,
//                   textPrimary: textPrimary,
//                   textSecondary: textSecondary,
//                 ),
//                 const SizedBox(height: 10),
//                 _FeeRow(
//                   label: 'Promo discount',
//                   labelColor: AppColors.primary,
//                   amount: '-\u20a6${_formatAmount(_promoDiscount)}',
//                   amountColor: AppColors.primary,
//                   textPrimary: textPrimary,
//                   textSecondary: textSecondary,
//                 ),
//                 Padding(
//                   padding: const EdgeInsets.symmetric(vertical: 12),
//                   child: Divider(color: border, height: 1),
//                 ),
//                 Row(
//                   mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                   children: [
//                     Text(
//                       'Total',
//                       style: TextStyle(
//                         fontSize: 16,
//                         fontWeight: FontWeight.w700,
//                         color: textPrimary,
//                       ),
//                     ),
//                     Text(
//                       '\u20a6${_formatAmount(_total)}',
//                       style: TextStyle(
//                         fontSize: 16,
//                         fontWeight: FontWeight.w700,
//                         color: textPrimary,
//                       ),
//                     ),
//                   ],
//                 ),
//               ],
//             ),
//           ),
//           const SizedBox(height: 100),
//         ],
//       ),
//       bottomNavigationBar: _BottomBar(
//         total: _total,
//         isDark: isDark,
//         surface: surface,
//         border: border,
//         textPrimary: textPrimary,
//       ),
//     );
//   }
//
//   String _formatAmount(int amount) {
//     return amount.toString().replaceAllMapped(
//       RegExp(r'(\d)(?=(\d{3})+$)'),
//       (m) => '${m[1]},',
//     );
//   }
// }
//
// // ---------------------------------------------------------------------------
// // Sub-widgets
// // ---------------------------------------------------------------------------
//
// class _SectionCard extends StatelessWidget {
//   const _SectionCard({
//     required this.child,
//     required this.isDark,
//     required this.surface,
//     required this.border,
//   });
//
//   final Widget child;
//   final bool isDark;
//   final Color surface;
//   final Color border;
//
//   @override
//   Widget build(BuildContext context) {
//     return Container(
//       padding: const EdgeInsets.all(16),
//       decoration: BoxDecoration(
//         color: surface,
//         borderRadius: BorderRadius.circular(16),
//         border: Border.all(color: border, width: 0.8),
//       ),
//       child: child,
//     );
//   }
// }
//
// class _FulfillmentToggle extends StatelessWidget {
//   const _FulfillmentToggle({
//     required this.selected,
//     required this.onChanged,
//     required this.surface,
//     required this.border,
//   });
//
//   final _FulfillmentMode selected;
//   final ValueChanged<_FulfillmentMode> onChanged;
//   final Color surface;
//   final Color border;
//
//   @override
//   Widget build(BuildContext context) {
//     return Container(
//       padding: const EdgeInsets.all(4),
//       decoration: BoxDecoration(
//         color: surface,
//         borderRadius: BorderRadius.circular(14),
//         border: Border.all(color: border, width: 0.8),
//       ),
//       child: Row(
//         children: [
//           _Tab(
//             icon: Icons.delivery_dining,
//             label: 'Delivery',
//             isSelected: selected == _FulfillmentMode.delivery,
//             onTap: () => onChanged(_FulfillmentMode.delivery),
//           ),
//           _Tab(
//             icon: Icons.shopping_bag_outlined,
//             label: 'Pickup',
//             isSelected: selected == _FulfillmentMode.pickup,
//             onTap: () => onChanged(_FulfillmentMode.pickup),
//           ),
//         ],
//       ),
//     );
//   }
// }
//
// class _Tab extends StatelessWidget {
//   const _Tab({
//     required this.icon,
//     required this.label,
//     required this.isSelected,
//     required this.onTap,
//   });
//
//   final IconData icon;
//   final String label;
//   final bool isSelected;
//   final VoidCallback onTap;
//
//   @override
//   Widget build(BuildContext context) {
//     return Expanded(
//       child: GestureDetector(
//         onTap: onTap,
//         child: AnimatedContainer(
//           duration: const Duration(milliseconds: 200),
//           padding: const EdgeInsets.symmetric(vertical: 10),
//           decoration: BoxDecoration(
//             color: isSelected ? AppColors.darkSurface : Colors.transparent,
//             borderRadius: BorderRadius.circular(10),
//             border: isSelected
//                 ? Border.all(color: AppColors.primary, width: 1.5)
//                 : null,
//           ),
//           child: Row(
//             mainAxisAlignment: MainAxisAlignment.center,
//             children: [
//               Icon(
//                 icon,
//                 size: 18,
//                 color: isSelected ? AppColors.primary : AppColors.textGrey,
//               ),
//               const SizedBox(width: 6),
//               Text(
//                 label,
//                 style: TextStyle(
//                   fontSize: 14,
//                   fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
//                   color: isSelected ? AppColors.primary : AppColors.textGrey,
//                 ),
//               ),
//             ],
//           ),
//         ),
//       ),
//     );
//   }
// }
//
// class _InfoRow extends StatelessWidget {
//   const _InfoRow({
//     required this.icon,
//     required this.iconColor,
//     required this.title,
//     required this.subtitle,
//     required this.textPrimary,
//     required this.textSecondary,
//     this.subtitleColor,
//   });
//
//   final IconData icon;
//   final Color iconColor;
//   final String title;
//   final String subtitle;
//   final Color textPrimary;
//   final Color textSecondary;
//   final Color? subtitleColor;
//
//   @override
//   Widget build(BuildContext context) {
//     return Padding(
//       padding: const EdgeInsets.symmetric(vertical: 12),
//       child: Row(
//         children: [
//           Icon(icon, color: iconColor, size: 22),
//           const SizedBox(width: 12),
//           Expanded(
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 Text(
//                   title,
//                   style: TextStyle(
//                     fontSize: 14,
//                     fontWeight: FontWeight.w600,
//                     color: textPrimary,
//                   ),
//                 ),
//                 const SizedBox(height: 2),
//                 Text(
//                   subtitle,
//                   style: TextStyle(
//                     fontSize: 13,
//                     color: subtitleColor ?? textSecondary,
//                   ),
//                 ),
//               ],
//             ),
//           ),
//           Icon(Icons.chevron_right, color: textSecondary, size: 20),
//         ],
//       ),
//     );
//   }
// }
//
// class _DeliveryOption extends StatelessWidget {
//   const _DeliveryOption({
//     required this.speed,
//     required this.selected,
//     required this.onTap,
//     required this.icon,
//     required this.iconBg,
//     required this.iconColor,
//     required this.title,
//     required this.subtitle,
//     required this.textPrimary,
//     required this.textSecondary,
//     required this.border,
//     required this.isDark,
//     this.badge,
//   });
//
//   final _DeliverySpeed speed;
//   final _DeliverySpeed selected;
//   final VoidCallback onTap;
//   final IconData icon;
//   final Color iconBg;
//   final Color iconColor;
//   final String title;
//   final String subtitle;
//   final String? badge;
//   final Color textPrimary;
//   final Color textSecondary;
//   final Color border;
//   final bool isDark;
//
//   bool get isSelected => speed == selected;
//
//   @override
//   Widget build(BuildContext context) {
//     return GestureDetector(
//       onTap: onTap,
//       child: Row(
//         children: [
//           Container(
//             width: 42,
//             height: 42,
//             decoration: BoxDecoration(color: iconBg, shape: BoxShape.circle),
//             child: Icon(icon, color: iconColor, size: 20),
//           ),
//           const SizedBox(width: 12),
//           Expanded(
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 Text(
//                   title,
//                   style: TextStyle(
//                     fontSize: 14,
//                     fontWeight: FontWeight.w600,
//                     color: textPrimary,
//                   ),
//                 ),
//                 const SizedBox(height: 2),
//                 Text(
//                   subtitle,
//                   style: TextStyle(fontSize: 12, color: textSecondary),
//                 ),
//               ],
//             ),
//           ),
//           if (badge != null) ...[
//             Text(
//               badge!,
//               style: TextStyle(
//                 fontSize: 13,
//                 color: textSecondary,
//                 fontWeight: FontWeight.w500,
//               ),
//             ),
//             const SizedBox(width: 8),
//           ],
//           _RadioIndicator(isSelected: isSelected),
//         ],
//       ),
//     );
//   }
// }
//
// class _RadioIndicator extends StatelessWidget {
//   const _RadioIndicator({required this.isSelected});
//
//   final bool isSelected;
//
//   @override
//   Widget build(BuildContext context) {
//     return AnimatedContainer(
//       duration: const Duration(milliseconds: 200),
//       width: 22,
//       height: 22,
//       decoration: BoxDecoration(
//         shape: BoxShape.circle,
//         border: Border.all(
//           color: isSelected ? AppColors.primary : AppColors.textGreyLight,
//           width: isSelected ? 0 : 1.5,
//         ),
//         color: isSelected ? AppColors.primary : Colors.transparent,
//       ),
//       child: isSelected
//           ? const Center(
//               child: Icon(Icons.circle, color: Colors.white, size: 10),
//             )
//           : null,
//     );
//   }
// }
//
// class _OrderItemRow extends StatelessWidget {
//   const _OrderItemRow({
//     required this.item,
//     required this.textPrimary,
//     required this.textSecondary,
//   });
//
//   final _OrderItem item;
//   final Color textPrimary;
//   final Color textSecondary;
//
//   @override
//   Widget build(BuildContext context) {
//     return Row(
//       children: [
//         Stack(
//           children: [
//             ClipRRect(
//               borderRadius: BorderRadius.circular(10),
//               child: Image.network(
//                 item.imageUrl,
//                 width: 68,
//                 height: 68,
//                 fit: BoxFit.cover,
//                 errorBuilder: (_, __, ___) => Container(
//                   width: 68,
//                   height: 68,
//                   color: AppColors.lightBorder,
//                   child: const Icon(
//                     Icons.fastfood_outlined,
//                     color: AppColors.textDisabled,
//                   ),
//                 ),
//               ),
//             ),
//             Positioned(
//               bottom: 4,
//               left: 4,
//               child: Container(
//                 padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
//                 decoration: BoxDecoration(
//                   color: Colors.white,
//                   borderRadius: BorderRadius.circular(6),
//                   boxShadow: [
//                     BoxShadow(
//                       color: Colors.black.withValues(alpha: 0.12),
//                       blurRadius: 4,
//                     ),
//                   ],
//                 ),
//                 child: Text(
//                   '${item.quantity}',
//                   style: const TextStyle(
//                     fontSize: 12,
//                     fontWeight: FontWeight.w700,
//                     color: AppColors.textGreyLight,
//                   ),
//                 ),
//               ),
//             ),
//           ],
//         ),
//         const SizedBox(width: 12),
//         Expanded(
//           child: Column(
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               Text(
//                 item.name,
//                 style: TextStyle(
//                   fontSize: 14,
//                   fontWeight: FontWeight.w600,
//                   color: textPrimary,
//                 ),
//               ),
//               const SizedBox(height: 3),
//               Text(
//                 item.description,
//                 style: TextStyle(fontSize: 12, color: textSecondary),
//               ),
//             ],
//           ),
//         ),
//         Text(
//           '\u20a6${_fmt(item.price)}',
//           style: TextStyle(
//             fontSize: 14,
//             fontWeight: FontWeight.w600,
//             color: textPrimary,
//           ),
//         ),
//       ],
//     );
//   }
//
//   String _fmt(int v) => v.toString().replaceAllMapped(
//     RegExp(r'(\d)(?=(\d{3})+$)'),
//     (m) => '${m[1]},',
//   );
// }
//
// class _ActionRow extends StatelessWidget {
//   const _ActionRow({
//     required this.icon,
//     required this.iconColor,
//     required this.title,
//     required this.subtitle,
//     required this.onTap,
//     required this.textPrimary,
//     required this.textSecondary,
//     this.actionLabel,
//     this.subtitleColor,
//     this.trailingWidget,
//   });
//
//   final IconData icon;
//   final Color iconColor;
//   final String title;
//   final String subtitle;
//   final Color? subtitleColor;
//   final String? actionLabel;
//   final Widget? trailingWidget;
//   final VoidCallback onTap;
//   final Color textPrimary;
//   final Color textSecondary;
//
//   @override
//   Widget build(BuildContext context) {
//     return GestureDetector(
//       onTap: onTap,
//       behavior: HitTestBehavior.opaque,
//       child: Padding(
//         padding: const EdgeInsets.symmetric(vertical: 12),
//         child: Row(
//           children: [
//             Icon(icon, color: iconColor, size: 22),
//             const SizedBox(width: 12),
//             Expanded(
//               child: Column(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   Text(
//                     title,
//                     style: TextStyle(
//                       fontSize: 14,
//                       fontWeight: FontWeight.w600,
//                       color: textPrimary,
//                     ),
//                   ),
//                   const SizedBox(height: 2),
//                   Text(
//                     subtitle,
//                     style: TextStyle(
//                       fontSize: 13,
//                       color: subtitleColor ?? textSecondary,
//                     ),
//                   ),
//                 ],
//               ),
//             ),
//             if (trailingWidget != null)
//               trailingWidget!
//             else if (actionLabel != null)
//               Row(
//                 mainAxisSize: MainAxisSize.min,
//                 children: [
//                   Text(
//                     actionLabel!,
//                     style: const TextStyle(
//                       fontSize: 14,
//                       fontWeight: FontWeight.w600,
//                       color: AppColors.primary,
//                     ),
//                   ),
//                   const SizedBox(width: 2),
//                   Icon(Icons.chevron_right, color: textSecondary, size: 18),
//                 ],
//               ),
//           ],
//         ),
//       ),
//     );
//   }
// }
//
// class _FeeRow extends StatelessWidget {
//   const _FeeRow({
//     required this.label,
//     required this.amount,
//     required this.textPrimary,
//     required this.textSecondary,
//     this.labelColor,
//     this.amountColor,
//     this.showInfo = false,
//   });
//
//   final String label;
//   final String amount;
//   final Color? labelColor;
//   final Color? amountColor;
//   final Color textPrimary;
//   final Color textSecondary;
//   final bool showInfo;
//
//   @override
//   Widget build(BuildContext context) {
//     return Row(
//       mainAxisAlignment: MainAxisAlignment.spaceBetween,
//       children: [
//         Row(
//           children: [
//             Text(
//               label,
//               style: TextStyle(
//                 fontSize: 14,
//                 color: labelColor ?? textSecondary,
//               ),
//             ),
//             if (showInfo) ...[
//               const SizedBox(width: 4),
//               Icon(Icons.info_outline, size: 14, color: textSecondary),
//             ],
//           ],
//         ),
//         Text(
//           amount,
//           style: TextStyle(
//             fontSize: 14,
//             fontWeight: FontWeight.w500,
//             color: amountColor ?? textPrimary,
//           ),
//         ),
//       ],
//     );
//   }
// }
//
// class _BottomBar extends StatelessWidget {
//   const _BottomBar({
//     required this.total,
//     required this.isDark,
//     required this.surface,
//     required this.border,
//     required this.textPrimary,
//   });
//
//   final int total;
//   final bool isDark;
//   final Color surface;
//   final Color border;
//   final Color textPrimary;
//
//   String _fmt(int v) => v.toString().replaceAllMapped(
//     RegExp(r'(\d)(?=(\d{3})+$)'),
//     (m) => '${m[1]},',
//   );
//
//   @override
//   Widget build(BuildContext context) {
//     return Container(
//       padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
//       decoration: BoxDecoration(
//         color: surface,
//         border: Border(top: BorderSide(color: border, width: 0.8)),
//       ),
//       child: Row(
//         children: [
//           Column(
//             mainAxisSize: MainAxisSize.min,
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               Text(
//                 'Total',
//                 style: TextStyle(
//                   fontSize: 12,
//                   color: isDark ? AppColors.textGreyLight : AppColors.textDark,
//                 ),
//               ),
//               Text(
//                 '\u20a6${_fmt(total)}',
//                 style: TextStyle(
//                   fontSize: 20,
//                   fontWeight: FontWeight.w800,
//                   color: textPrimary,
//                 ),
//               ),
//             ],
//           ),
//           const SizedBox(width: 16),
//           Expanded(
//             child: SizedBox(
//               height: 52,
//               child: ElevatedButton(
//                 onPressed: () {},
//                 style: ElevatedButton.styleFrom(
//                   backgroundColor: AppColors.primary,
//                   foregroundColor: Colors.white,
//                   shape: RoundedRectangleBorder(
//                     borderRadius: BorderRadius.circular(14),
//                   ),
//                   elevation: 0,
//                 ),
//                 child: Text(
//                   'Place order \u2022 \u20a6${_fmt(total)}',
//                   style: const TextStyle(
//                     fontSize: 16,
//                     fontWeight: FontWeight.w700,
//                   ),
//                 ),
//               ),
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }
//
// // ---------------------------------------------------------------------------
// // Data model
// // ---------------------------------------------------------------------------
//
// class _OrderItem {
//   const _OrderItem({
//     required this.imageUrl,
//     required this.name,
//     required this.description,
//     required this.price,
//     required this.quantity,
//   });
//
//   final String imageUrl;
//   final String name;
//   final String description;
//   final int price;
//   final int quantity;
// }
