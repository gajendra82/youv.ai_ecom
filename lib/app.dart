import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'core/network/api_client.dart';
import 'core/payment/payment_service_factory.dart';
import 'core/theme/app_theme.dart';
import 'features/address/presentation/cubit/address_cubit.dart';
import 'features/appoinments/presentation/cubit/appointment_cubit.dart';
import 'features/auth/presentation/bloc/auth_cubit.dart';
import 'features/cart/presentation/bloc/cart_cubit.dart';
import 'features/loyalty/presentation/cubit/loyalty_cubit.dart';
import 'features/payment/presentation/cubit/payment_cubit.dart';
import 'features/shop/data/repositories/product_repository.dart';
import 'features/shop/presentation/bloc/product_bloc.dart';
import 'features/shop/presentation/pages/home_shell_page.dart';
import 'features/transactions/presentation/cubit/order_cubit.dart';
import 'features/transactions/presentation/cubit/transaction_cubit.dart';
import 'features/wishlist/presentation/cubit/wishlist_cubit.dart';

class YouvAiApp extends StatelessWidget {
  const YouvAiApp({super.key, ApiClient? apiClient}) : _apiClient = apiClient;

  final ApiClient? _apiClient;

  @override
  Widget build(BuildContext context) {
    final apiClient = _apiClient ?? ApiClient();

    final repository = HttpProductRepository(apiClient: apiClient);

    return MultiRepositoryProvider(
      providers: [
        RepositoryProvider<ApiClient>.value(value: apiClient),
        RepositoryProvider<ProductRepository>.value(value: repository),
      ],
      child: MultiBlocProvider(
        providers: [
          BlocProvider(create: (_) => AuthCubit(apiClient: apiClient)),  // login manager
          BlocProvider(create: (_) => CartCubit(apiClient: apiClient)),  // cart manager
          BlocProvider(create: (_) => AddressCubit(apiClient: apiClient)),
          BlocProvider(create: (_) => TransactionCubit(apiClient: apiClient)),
          BlocProvider(create: (_) => OrderCubit(apiClient: apiClient)),
          BlocProvider(create: (_) => LoyaltyCubit(apiClient: apiClient)),
          BlocProvider(create: (_) => WishlistCubit()),
          BlocProvider(
            create: (_) => PaymentCubit(
              paymentService: PaymentServiceFactory.create(),
              apiClient: apiClient,
            ),
          ),
          BlocProvider(create: (_) => AppointmentCubit(apiClient: apiClient)),  // appoinment manager
          BlocProvider(
            create: (context) => ProductBloc(context.read<ProductRepository>()),  // product manager  
          ),  // app.dart prepares all this manager and than start the app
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
