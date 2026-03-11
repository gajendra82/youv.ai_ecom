import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:http/http.dart' as http;

import 'core/theme/app_theme.dart';
import 'features/cart/presentation/bloc/cart_cubit.dart';
import 'features/shop/data/repositories/product_repository.dart';
import 'features/shop/presentation/bloc/product_bloc.dart';
import 'features/shop/presentation/pages/home_shell_page.dart';

class YouvAiApp extends StatelessWidget {
  const YouvAiApp({super.key, ProductRepository? repository})
    : _repository = repository;

  final ProductRepository? _repository;

  @override
  Widget build(BuildContext context) {
    final repository =
        _repository ??
        HttpProductRepository(
          client: http.Client(),
          baseUrl: 'https://fakestoreapi.com',
        );

    return RepositoryProvider<ProductRepository>.value(
      value: repository,
      child: MultiBlocProvider(
        providers: [
          BlocProvider(create: (_) => CartCubit()),
          BlocProvider(
            create: (context) =>
                ProductBloc(context.read<ProductRepository>())
                  ..add(const ProductsRequested()),
          ),
        ],
        child: MaterialApp(
          debugShowCheckedModeBanner: false,
          title: 'youV.ai Shop',
          theme: AppTheme.light,
          home: const HomeShellPage(),
        ),
      ),
    );
  }
}
