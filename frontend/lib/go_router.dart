import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:laptrinhdidong/common/widgets/loading_page.dart';
import 'package:laptrinhdidong/features/auth/screens/forgot_password.dart';
import 'package:laptrinhdidong/features/auth/screens/login.dart';
import 'package:laptrinhdidong/features/auth/screens/reset_password.dart';
import 'package:laptrinhdidong/features/auth/screens/signup.dart';
import 'package:laptrinhdidong/features/auth/screens/verifycation.dart';
import 'package:laptrinhdidong/features/auth/state/user.dart';
import 'package:laptrinhdidong/features/main/features/Cart/controller/cart_controller_async_notifier.dart';
import 'package:laptrinhdidong/features/main/features/Cart/screens/cart_screen.dart';
import 'package:laptrinhdidong/features/main/features/ChatBot/screen/chatbot_screen.dart';
import 'package:laptrinhdidong/features/main/features/Home/screen/home_screen.dart';
import 'package:laptrinhdidong/features/main/features/Home/screen/product_detail_screen.dart';
import 'package:laptrinhdidong/features/main/features/Home/screen/products_by_category_screen.dart';
import 'package:laptrinhdidong/features/main/features/Order/screens/my_order_screen.dart';
import 'package:laptrinhdidong/features/main/features/Order/screens/order_complete_screen.dart';
import 'package:laptrinhdidong/features/main/features/Order/screens/order_confirm_screen.dart';
import 'package:laptrinhdidong/features/main/features/Order/screens/review_detail_screen.dart';
import 'package:laptrinhdidong/features/main/features/Profile/screen/profile_screen.dart';
import 'package:laptrinhdidong/features/main/features/TransactionWallet/screen/transaction_wallet_screen.dart';
import 'package:laptrinhdidong/features/main/features/Wallet/screen/deposit_failed_screen.dart';
import 'package:laptrinhdidong/features/main/features/Wallet/screen/deposit_screen.dart';
import 'package:laptrinhdidong/features/main/features/Wallet/screen/deposit_success_screen.dart';
import 'package:laptrinhdidong/features/main/features/reviews/screens/review_screen.dart';
import 'package:laptrinhdidong/features/main/features/Search/screen/search_screen.dart';
import 'package:laptrinhdidong/features/main/screen/main_screen.dart';
import 'package:laptrinhdidong/features/test/screen/test.dart';
import 'package:laptrinhdidong/features/test/screen/test1.dart';
import 'package:laptrinhdidong/go_route_names.dart';

final GoRouterProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    initialLocation: '/auth/login',
    redirect: (context, state) {





      final authAsync = ref.watch(UserNotifierStateProvider);

      if (authAsync.isLoading) return '/auth/loading';

      final user = authAsync.value?.user;
      final location = state.matchedLocation;

      final isAuthPage =
          location == '/auth/login' || location == '/auth/signup' || location == '/auth/forgot-password';

      final isNavigateFromForgotPassword = state.uri.queryParameters['isNavigateFromForgotPassword'] == 'true';

      if (user == null) {
        if(location.startsWith('/auth/verify') && isNavigateFromForgotPassword){
          return null;
        }

        if(location.startsWith('/auth/reset-password')){
          return null;
        }

        return isAuthPage ? null : '/auth/login';
      }


      if (!user.emailVerified) {
        final verifyPath = '/auth/verify/${user.email}?isNavigateFromForgotPassword=false';
        return location.startsWith('/auth/verify')  ? null : verifyPath;
      }

      if (isAuthPage) return '/main/home';



      return null;
    },

    routes: [
      GoRoute(
        path: '/test',
        name: 'test',
        builder: (context, state) {

          final value = state.extra as String?;
          return Test();
        },
      ),
      GoRoute(
        path: '/test1',
        name: 'test1',
        builder: (context, state) => const Test1(),
      ),
      GoRoute(
        path: '/auth/loading',
        name: GoRouteNames.loadingPage,
        builder: (context, state) => const LoadingPage(),
      ),
      GoRoute(
        path: '/auth/login',
        name: GoRouteNames.login,
        builder: (context, state) => const Login(),
      ),
      GoRoute(
        path: '/auth/forgot-password',
        name: GoRouteNames.forgotPassword,
        builder: (context, state) => const ForgotPassword(),
      ),
      GoRoute(path: '/auth/reset-password',name: GoRouteNames.resetPassword,builder: (context,state){
        final token = state.uri.queryParameters['token'] as String;
        return ResetPassword(token: token);
      }),
      GoRoute(
        path: '/auth/signup',
        name: GoRouteNames.signup,
        builder: (context, state) => const Signup(),
      ),
      GoRoute(
        path: '/auth/verify/:email',
        name: GoRouteNames.verify,
        builder: (context, state) {
          final email = state.pathParameters['email'] as String;
          final isNavigateFromForgotPassword = state.uri.queryParameters['isNavigateFromForgotPassword'] == 'true';
          return Verifycation(email: email,isNavigateFromForgotPassword: isNavigateFromForgotPassword,);
        },
      ),
      GoRoute(
        path: '/product/detail/:productId',
        name: GoRouteNames.productDetail,
        builder: (context, state) {
          final productId = state.pathParameters['productId'] as String;

          return ProductDetailScreen(productId: productId);
        },
      ),

      GoRoute(path: '/product/category/:categoryId/:nameCategory',name: GoRouteNames.productsByCategory,builder: (context,state){
        final categoryId = state.pathParameters['categoryId'] as String;
        final nameCategory = state.pathParameters['nameCategory'] as String;

        return ProductsByCategoryScreen(categoryId: categoryId,nameCategory: nameCategory);
      }),

      GoRoute(path: '/cart',name: GoRouteNames.cart,builder: (context,state){
        return CartScreen();
      }),

      GoRoute(path: '/wallet/:userId/deposit',name: GoRouteNames.depositScreen,builder: (context,state){
        final userId = state.pathParameters['userId'] as String;
        return DepositScreen(userId: userId,);
      }),

      GoRoute(path: '/payment/:transactionId/failed',name: GoRouteNames.depositFailedScreen,builder: (context,state){
        final transactionId = state.pathParameters['transactionId'] as String;
        return DepositFailedScreen(transactionId: transactionId,);
      }),
      GoRoute(path: '/payment/:transactionId/success',name: GoRouteNames.depositSuccessScreen,builder: (context,state){
        final transactionId = state.pathParameters['transactionId'] as String;
        return DepositSuccessScreen(transactionId: transactionId,);
      }),
      GoRoute(path: '/order-confirm',name: GoRouteNames.orderConfirmScreen,builder: (context,state){
        return OrderConfirmScreen(

        );
      }),
      GoRoute(path: '/order-complete',name: GoRouteNames.orderCompleteScreen,builder: (context,state){
        return OrderCompleteScreen(

        );
      }),
      GoRoute(path: '/transaction-wallet',name: GoRouteNames.transactionWalletScreen, builder: (context,state){
        return TransactionWalletScreen();
      }),

      GoRoute(path: "/review",name: GoRouteNames.reviewScreen,builder: (context,state){
        return ReviewScreen();
      }),

      GoRoute(path: '/search',name: GoRouteNames.mainSearch,builder: (context,state){
        return SearchScreen();
      }),

      GoRoute(
        path: '/chatbot',
        name: GoRouteNames.chatBot,
        builder: (context, state) => const ChatBotScreen(),
      ),

      GoRoute(path: '/my-order-screen/:userId',name: GoRouteNames.myOrderScreen,builder: (context,state){
        final idx = state.extra as int;
        return MyOrderScreen(
          idx: idx,
        );
      }),

      GoRoute(path: '/order/review-detail/:orderId/:productId',name: GoRouteNames.reviewDetail,builder: (context,state){
        final orderId = state.pathParameters['orderId'] as String;
        final productId = state.pathParameters['productId'] as String;
        return ReviewDetailScreen(orderId: orderId, productId: productId);
      }),

      /*
          Giải thích: Khi navigate hoặc redirect tới /main/home thì ShellRoute.builder
          sẽ được chạy trước sau đó nó mới build cái GoRoute lúc đầu,
          => Sau khi build xong GoRoute lúc đầu nó sẽ truyền cái widget đó vào child
          - Sử dụng ShellRoute khi muốn giữ layout giữa các màn hình
          - Nếu một GoRoute nằm trong ShellRoute thì các route con của GoRoute đó sẽ được
          khai báo trong routes của chính GoRoute đó.
       */
      ShellRoute(
        builder: (context, state, child) {
          final authState = ref.watch(UserNotifierStateProvider);

          return MainScreen(state: state);
        },
        routes: [
          GoRoute(
            path: '/main/home',
            name: GoRouteNames.mainHome,
            builder: (context, state) => SizedBox.shrink(),
          ),
          GoRoute(
            path: '/main/wallet',
            name: GoRouteNames.mainWallet,
            builder: (context, state) => SizedBox.shrink(),
          ),
          GoRoute(
            path: '/main/cart',
            name: GoRouteNames.mainCart,
            pageBuilder: (context,state) => NoTransitionPage(key: state.pageKey, child: const SizedBox.shrink()),

          ),
          GoRoute(
            path: '/main/profile',
            name: GoRouteNames.mainProfile,
            builder: (context, state) => SizedBox.shrink(),
          ),

        ],
      ),
    ],
  );
});
