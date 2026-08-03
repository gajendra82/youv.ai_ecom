import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../theme/app_theme.dart';
import '../navigation/shell_navigation.dart';
import '../../features/cart/presentation/bloc/cart_cubit.dart';

/// Cart icon with live badge count. Tapping opens the Cart tab.
class CartIconButton extends StatelessWidget {
  const CartIconButton({
    super.key,
    this.backgroundColor,
    this.iconColor,
  });

  final Color? backgroundColor;
  final Color? iconColor;

  void _openCart(BuildContext context) {
    Navigator.of(context).popUntil((route) => route.isFirst);
    ShellNavigation.goToCart();
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<CartCubit, CartState>(
      buildWhen: (prev, curr) => prev.totalItems != curr.totalItems,
      builder: (context, state) {
        final count = state.totalItems;
        return Padding(
          padding: const EdgeInsets.only(right: 8),
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Material(
                color: backgroundColor ?? Colors.white,
                shape: const CircleBorder(),
                elevation: 0,
                child: InkWell(
                  customBorder: const CircleBorder(),
                  onTap: () => _openCart(context),
                  child: SizedBox(
                    width: 40,
                    height: 40,
                    child: Icon(
                      Icons.shopping_bag_outlined,
                      size: 20,
                      color: iconColor ?? AppColors.text,
                    ),
                  ),
                ),
              ),
              if (count > 0)
                Positioned(
                  right: -2,
                  top: -2,
                  child: Container(
                    constraints:
                        const BoxConstraints(minWidth: 18, minHeight: 18),
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    decoration: BoxDecoration(
                      color: AppColors.primaryDeep,
                      borderRadius: BorderRadius.circular(99),
                      border: Border.all(color: Colors.white, width: 1.5),
                    ),
                    child: Center(
                      child: Text(
                        count > 99 ? '99+' : '$count',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                          height: 1,
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}
