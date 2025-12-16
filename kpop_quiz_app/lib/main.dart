import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'core/theme/app_theme.dart';
import 'core/theme/app_colors.dart';
import 'core/utils/router.dart';
import 'data/services/supabase_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Configurar orientação apenas para retrato
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  // Configurar barra de status
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
      systemNavigationBarColor: AppColors.primaryBackground,
      systemNavigationBarIconBrightness: Brightness.light,
    ),
  );

  // Inicializar Supabase
  await SupabaseService.initialize();

  runApp(
    const ProviderScope(
      child: KpopQuizApp(),
    ),
  );
}

class KpopQuizApp extends StatelessWidget {
  const KpopQuizApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'K-pop Quiz',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.darkTheme,
      routerConfig: router,
      builder: (context, child) {
        // Wrapper para centralizar e limitar largura no web
        return LayoutBuilder(
          builder: (context, constraints) {
            // Largura máxima para simular mobile (iPhone 14 Pro Max)
            const double maxWidth = 430;
            const double maxHeight = 932;
            
            // Se estiver no web com tela grande, centraliza
            if (constraints.maxWidth > maxWidth) {
              return Container(
                color: const Color(0xFF0A0610), // Fundo escuro atrás do app
                child: Center(
                  child: Container(
                    width: maxWidth,
                    height: constraints.maxHeight > maxHeight 
                        ? maxHeight 
                        : constraints.maxHeight,
                    decoration: BoxDecoration(
                      color: AppColors.primaryBackground,
                      borderRadius: BorderRadius.circular(24),
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.primaryAccent.withValues(alpha: 0.2),
                          blurRadius: 40,
                          spreadRadius: 0,
                        ),
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.5),
                          blurRadius: 60,
                          spreadRadius: 10,
                        ),
                      ],
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: child,
                  ),
                ),
              );
            }
            
            // Em telas pequenas, usa tela cheia
            return child ?? const SizedBox.shrink();
          },
        );
      },
    );
  }
}
