import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/providers.dart';
import '../../../data/models/user_model.dart';
import '../../../data/services/supabase_service.dart';
import '../../../shared/widgets/neon_button.dart';

/// Tela de Perfil - Combinação Gaming + Social Fandom
/// Inspirado nos temas do JSON: eSports premium escuro com acentos dourados
/// e social vibrante com roxo/neon
class ProfileScreen extends ConsumerStatefulWidget {
  const ProfileScreen({super.key});

  @override
  ConsumerState<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends ConsumerState<ProfileScreen> 
    with SingleTickerProviderStateMixin {
  AppUser? _user;
  bool _isLoading = true;
  bool _isUploadingImage = false;
  int _rankPosition = 0;
  late AnimationController _glowController;
  final ImagePicker _imagePicker = ImagePicker();

  // Cores do tema Gaming
  static const Color _bgColor = Color(0xFF1B1B21);
  static const Color _cardBg = Color(0xFF2C2C35);
  static const Color _goldAccent = Color(0xFFFFB84C);
  static const Color _purpleAccent = Color(0xFF8A2BE2);
  
  // Cores do tema Social Fandom
  static const Color _pinkAccent = Color(0xFFFF69B4);
  static const Color _cyanNeon = Color(0xFF00FFFF);
  static const Color _magentaAccent = Color(0xFFD91C80);

  @override
  void initState() {
    super.initState();
    _glowController = AnimationController(
      duration: const Duration(seconds: 2),
      vsync: this,
    )..repeat(reverse: true);
    _loadUserData();
  }

  @override
  void dispose() {
    _glowController.dispose();
    super.dispose();
  }

  Future<void> _loadUserData() async {
    final userId = SupabaseService.currentUser?.id;
    if (userId == null) {
      setState(() => _isLoading = false);
      return;
    }

    try {
      final userRepository = ref.read(userRepositoryProvider);
      final user = await userRepository.getUserProfile(userId);
      final rank = await userRepository.getUserRankPosition(userId);

      setState(() {
        _user = user;
        _rankPosition = rank;
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _pickAndUploadImage() async {
    if (!SupabaseService.isAuthenticated) {
      _showSnackBar('Faça login para alterar sua foto', isError: true);
      return;
    }

    try {
      final XFile? pickedFile = await _imagePicker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 512,
        maxHeight: 512,
        imageQuality: 85,
      );

      if (pickedFile == null) return;

      setState(() => _isUploadingImage = true);

      final userId = SupabaseService.currentUser!.id;
      final bytes = await pickedFile.readAsBytes();
      final fileExt = pickedFile.name.split('.').last;
      final fileName = '$userId/avatar.$fileExt';

      // Upload para Supabase Storage
      await SupabaseService.client.storage
          .from('avatars')
          .uploadBinary(
            fileName,
            bytes,
            fileOptions: FileOptions(upsert: true),
          );

      // Pegar URL pública
      final imageUrl = SupabaseService.client.storage
          .from('avatars')
          .getPublicUrl(fileName);

      // Atualizar perfil do usuário
      await SupabaseService.client
          .from('users')
          .update({'avatar_url': imageUrl})
          .eq('id', userId);

      // Recarregar dados
      await _loadUserData();

      _showSnackBar('Foto atualizada com sucesso! 📸');
    } catch (e) {
      _showSnackBar('Erro ao atualizar foto: $e', isError: true);
    } finally {
      if (mounted) {
        setState(() => _isUploadingImage = false);
      }
    }
  }

  void _showSnackBar(String message, {bool isError = false}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? AppColors.error : _pinkAccent,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        margin: const EdgeInsets.all(16),
      ),
    );
  }

  void _showImageOptions() {
    showModalBottomSheet(
      context: context,
      backgroundColor: _cardBg,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) => Container(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.3),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 20),
            const Text(
              'Foto de Perfil',
              style: TextStyle(
                color: Colors.white,
                fontSize: 20,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 20),
            _buildImageOptionButton(
              icon: Icons.photo_library_rounded,
              label: 'Escolher da Galeria',
              color: _pinkAccent,
              onTap: () {
                Navigator.pop(context);
                _pickAndUploadImage();
              },
            ),
            const SizedBox(height: 12),
            if (_user?.avatarUrl != null) ...[
              _buildImageOptionButton(
                icon: Icons.delete_rounded,
                label: 'Remover Foto',
                color: AppColors.error,
                onTap: () {
                  Navigator.pop(context);
                  _removeProfileImage();
                },
              ),
            ],
            const SizedBox(height: 12),
            _buildImageOptionButton(
              icon: Icons.close_rounded,
              label: 'Cancelar',
              color: Colors.white.withOpacity(0.5),
              onTap: () => Navigator.pop(context),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildImageOptionButton({
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(
          color: color.withOpacity(0.15),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: color.withOpacity(0.3)),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: color, size: 22),
            const SizedBox(width: 10),
            Text(
              label,
              style: TextStyle(
                color: color,
                fontWeight: FontWeight.w600,
                fontSize: 15,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _removeProfileImage() async {
    try {
      setState(() => _isUploadingImage = true);

      final userId = SupabaseService.currentUser!.id;

      // Remover do Storage (opcional, pode dar erro se não existir)
      try {
        await SupabaseService.client.storage
            .from('avatars')
            .remove(['$userId/avatar.jpg', '$userId/avatar.png', '$userId/avatar.jpeg']);
      } catch (_) {}

      // Atualizar perfil do usuário
      await SupabaseService.client
          .from('users')
          .update({'avatar_url': null})
          .eq('id', userId);

      // Recarregar dados
      await _loadUserData();

      _showSnackBar('Foto removida!');
    } catch (e) {
      _showSnackBar('Erro ao remover foto', isError: true);
    } finally {
      if (mounted) {
        setState(() => _isUploadingImage = false);
      }
    }
  }

  Future<void> _logout() async {
    final authService = ref.read(authServiceProvider);
    await authService.signOut();
    if (mounted) {
      context.go('/');
    }
  }

  @override
  Widget build(BuildContext context) {
    final isLoggedIn = SupabaseService.isAuthenticated;

    return Scaffold(
      backgroundColor: _bgColor,
      body: Stack(
        children: [
          // Header com gradiente roxo/magenta
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: Container(
              height: 300,
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    _purpleAccent,
                    _magentaAccent,
                    _pinkAccent,
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
              child: CustomPaint(
                painter: ConfettiPainter(),
              ),
            ),
          ),
          
          // Conteúdo principal
          SafeArea(
            child: Column(
              children: [
                // Top Bar com botões
                _buildTopBar(),
                
                // Conteúdo scrollável
                Expanded(
                  child: SingleChildScrollView(
                    child: Column(
                      children: [
                        const SizedBox(height: 20),
                        
                        // Avatar e informações básicas
                        _buildProfileHeader(),
                        
                        const SizedBox(height: 20),
                        
                        // Card principal com conteúdo
                        Container(
                          margin: const EdgeInsets.symmetric(horizontal: 16),
                          decoration: BoxDecoration(
                            color: _cardBg,
                            borderRadius: BorderRadius.circular(24),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.4),
                                blurRadius: 20,
                                offset: const Offset(0, -5),
                              ),
                            ],
                          ),
                          child: Column(
                            children: [
                              const SizedBox(height: 24),
                              
                              if (!isLoggedIn)
                                _buildGuestContent()
                              else if (_isLoading)
                                const Padding(
                                  padding: EdgeInsets.all(40),
                                  child: CircularProgressIndicator(
                                    color: _goldAccent,
                                  ),
                                )
                              else
                                _buildUserContent(),
                              
                              const SizedBox(height: 24),
                            ],
                          ),
                        ),
                        
                        const SizedBox(height: 100),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTopBar() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        children: [
          // Botão voltar com estilo sharp (Gaming theme)
          GestureDetector(
            onTap: () => context.go('/'),
            child: Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.2),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: Colors.white.withOpacity(0.3),
                  width: 1,
                ),
              ),
              child: const Icon(
                Icons.arrow_back_ios_new_rounded,
                color: Colors.white,
                size: 18,
              ),
            ),
          ),
          
          const Spacer(),
          
          // Título
          const Text(
            'PERFIL',
            style: TextStyle(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.w800,
              letterSpacing: 2,
            ),
          ),
          
          const Spacer(),
          
          // Botão configurações
          GestureDetector(
            onTap: () {},
            child: Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.2),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: Colors.white.withOpacity(0.3),
                  width: 1,
                ),
              ),
              child: const Icon(
                Icons.settings_rounded,
                color: Colors.white,
                size: 18,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProfileHeader() {
    final isLoggedIn = SupabaseService.isAuthenticated;
    final hasAvatar = _user?.avatarUrl != null && _user!.avatarUrl!.isNotEmpty;
    
    return Column(
      children: [
        // Avatar com borda dourada e glow (Gaming theme)
        GestureDetector(
          onTap: isLoggedIn ? _showImageOptions : null,
          child: Stack(
            alignment: Alignment.center,
            children: [
              // Glow effect animado
              AnimatedBuilder(
                animation: _glowController,
                builder: (context, child) {
                  return Container(
                    width: 130,
                    height: 130,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: _goldAccent.withOpacity(0.3 + (_glowController.value * 0.3)),
                          blurRadius: 30 + (_glowController.value * 10),
                          spreadRadius: 5,
                        ),
                        BoxShadow(
                          color: _purpleAccent.withOpacity(0.2),
                          blurRadius: 40,
                          spreadRadius: 2,
                        ),
                      ],
                    ),
                  );
                },
              ),
              
              // Borda dourada do avatar (Gaming theme: avatarBorder: 3px solid #FFB84C)
              Container(
                width: 115,
                height: 115,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: _goldAccent, width: 3),
                  gradient: const LinearGradient(
                    colors: [_goldAccent, Color(0xFFFFD700), _goldAccent],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
                padding: const EdgeInsets.all(3),
                child: Container(
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    color: _cardBg,
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: _isUploadingImage
                      ? const Center(
                          child: SizedBox(
                            width: 40,
                            height: 40,
                            child: CircularProgressIndicator(
                              color: _goldAccent,
                              strokeWidth: 3,
                            ),
                          ),
                        )
                      : hasAvatar
                          ? CachedNetworkImage(
                              imageUrl: _user!.avatarUrl!,
                              fit: BoxFit.cover,
                              width: double.infinity,
                              height: double.infinity,
                              placeholder: (context, url) => const Center(
                                child: CircularProgressIndicator(
                                  color: _goldAccent,
                                  strokeWidth: 2,
                                ),
                              ),
                              errorWidget: (context, url, error) => Center(
                                child: Text(
                                  _user!.username?.substring(0, 1).toUpperCase() ?? '👤',
                                  style: const TextStyle(fontSize: 44),
                                ),
                              ),
                            )
                          : Center(
                              child: Text(
                                isLoggedIn && _user != null
                                    ? (_user!.username?.substring(0, 1).toUpperCase() ?? '👤')
                                    : '💜',
                                style: const TextStyle(fontSize: 44),
                              ),
                            ),
                ),
              ),
              
              // Botão de editar foto (apenas se logado)
              if (isLoggedIn)
                Positioned(
                  bottom: 5,
                  left: 5,
                  child: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: _pinkAccent,
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white, width: 2),
                      boxShadow: [
                        BoxShadow(
                          color: _pinkAccent.withOpacity(0.5),
                          blurRadius: 8,
                        ),
                      ],
                    ),
                    child: const Icon(
                      Icons.camera_alt_rounded,
                      color: Colors.white,
                      size: 16,
                    ),
                  ),
                ),
              
              // Badge de nível (Gaming theme - estilo coroa roxa)
              Positioned(
                bottom: 0,
                right: 0,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [_goldAccent, Color(0xFFFF8C00)],
                    ),
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: [
                      BoxShadow(
                        color: _goldAccent.withOpacity(0.6),
                        blurRadius: 10,
                        spreadRadius: 1,
                      ),
                    ],
                    border: Border.all(color: Colors.white.withOpacity(0.3), width: 1),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.star_rounded, color: Colors.white, size: 14),
                      const SizedBox(width: 4),
                      Text(
                        'LV ${_calculateLevel()}',
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w800,
                          fontSize: 12,
                          letterSpacing: 0.5,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              
              // Coroa para premium/VIP (Social Fandom theme - #8A2BE2)
              if (_rankPosition > 0 && _rankPosition <= 3)
                Positioned(
                  top: -5,
                  child: Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color: _purpleAccent,
                      borderRadius: BorderRadius.circular(8),
                      boxShadow: [
                        BoxShadow(
                          color: _purpleAccent.withOpacity(0.5),
                          blurRadius: 8,
                        ),
                      ],
                    ),
                    child: const Text('👑', style: TextStyle(fontSize: 16)),
                  ),
                ),
            ],
          ),
        ),
        
        const SizedBox(height: 18),
        
        // Nome do usuário
        Text(
          isLoggedIn && _user != null
              ? (_user!.username ?? 'Jogador')
              : 'Visitante',
          style: const TextStyle(
            fontSize: 26,
            fontWeight: FontWeight.w800,
            color: Colors.white,
            letterSpacing: 0.5,
          ),
        ),
        
        const SizedBox(height: 10),
        
        // Badges de estatísticas rápidas (Social Fandom style - pill)
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _buildQuickStatBadge('⭐', '${_user?.totalScore ?? 0}', _goldAccent),
            const SizedBox(width: 10),
            _buildQuickStatBadge('🎮', '${_user?.gamesPlayed ?? 0}', _cyanNeon),
            const SizedBox(width: 10),
            _buildQuickStatBadge('✅', '${_user?.correctAnswers ?? 0}', _pinkAccent),
          ],
        ),
      ],
    );
  }

  int _calculateLevel() {
    final score = _user?.totalScore ?? 0;
    if (score >= 10000) return 10;
    if (score >= 5000) return 8;
    if (score >= 2000) return 5;
    if (score >= 1000) return 3;
    if (score >= 500) return 2;
    return 1;
  }

  Widget _buildQuickStatBadge(String emoji, String value, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.15),
        borderRadius: BorderRadius.circular(20), // Pill style (Social Fandom)
        border: Border.all(color: color.withOpacity(0.4), width: 1),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(emoji, style: const TextStyle(fontSize: 14)),
          const SizedBox(width: 6),
          Text(
            value,
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w700,
              fontSize: 14,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGuestContent() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        children: [
          // Premium Banner (Social Fandom - #FF69B4)
          _buildPremiumBanner(),
          
          const SizedBox(height: 28),
          
          // Meus Grupos K-pop
          _buildSectionTitle('Meus Grupos', Icons.favorite_rounded, _pinkAccent),
          
          const SizedBox(height: 14),
          
          _buildKpopGroupsGrid(),
          
          const SizedBox(height: 28),
          
          // Botões de ação (pill style - Social Fandom)
          NeonButton(
            text: 'Criar Conta',
            onPressed: () => context.push('/register'),
            icon: Icons.person_add_rounded,
          ),
          
          const SizedBox(height: 12),
          
          NeonButton(
            text: 'Fazer Login',
            onPressed: () => context.push('/login'),
            icon: Icons.login_rounded,
            isOutlined: true,
          ),
        ],
      ),
    );
  }

  Widget _buildUserContent() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        children: [
          // Premium Banner
          _buildPremiumBanner(),
          
          const SizedBox(height: 24),
          
          // Stats Card detalhado (Gaming theme - sharp corners)
          _buildDetailedStatsCard(),
          
          const SizedBox(height: 24),
          
          // Conquistas (com neon glow - Social Fandom)
          _buildSectionTitle('Conquistas', Icons.emoji_events_rounded, _goldAccent),
          
          const SizedBox(height: 14),
          
          _buildAchievementsGrid(),
          
          const SizedBox(height: 24),
          
          // Meus Grupos K-pop
          _buildSectionTitle('Meus Grupos', Icons.favorite_rounded, _pinkAccent),
          
          const SizedBox(height: 14),
          
          _buildKpopGroupsGrid(),
          
          const SizedBox(height: 28),
          
          // Botão Logout
          NeonButton(
            text: 'Sair da Conta',
            onPressed: _logout,
            icon: Icons.logout_rounded,
            color: AppColors.error,
            isOutlined: true,
          ),
        ],
      ),
    );
  }

  // Calcula o progresso para Premium
  double get _premiumProgress {
    if (_user == null) return 0.0;
    const requiredPoints = 5000;
    const requiredGames = 50;
    const requiredCorrect = 200;

    final pointsProgress = (_user!.totalScore / requiredPoints).clamp(0.0, 1.0);
    final gamesProgress = (_user!.gamesPlayed / requiredGames).clamp(0.0, 1.0);
    final correctProgress = (_user!.correctAnswers / requiredCorrect).clamp(0.0, 1.0);

    return [pointsProgress, gamesProgress, correctProgress]
        .reduce((a, b) => a > b ? a : b);
  }

  bool get _isPremium => _premiumProgress >= 1.0;

  Widget _buildPremiumBanner() {
    final progress = _premiumProgress;
    final progressPercent = (progress * 100).toInt();

    return GestureDetector(
      onTap: () => context.push('/premium'),
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: _isPremium 
                ? [_goldAccent, const Color(0xFFFF8C00), _goldAccent]
                : [_pinkAccent, const Color(0xFFFF1493), _magentaAccent],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: (_isPremium ? _goldAccent : _pinkAccent).withOpacity(0.4),
              blurRadius: 20,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Row(
          children: [
            // Ícone com glow neon (Social Fandom - neon_icon_glow)
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.2),
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(
                    color: Colors.white.withOpacity(0.3),
                    blurRadius: 10,
                  ),
                ],
              ),
              child: const Text('👑', style: TextStyle(fontSize: 26)),
            ),
            
            const SizedBox(width: 16),
            
            // Texto e progress bar
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _isPremium ? 'VOCÊ É PREMIUM!' : 'K-POP PREMIUM',
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w800,
                      fontSize: 16,
                      letterSpacing: 1,
                    ),
                  ),
                  const SizedBox(height: 6),
                  // Progress bar
                  Container(
                    height: 6,
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.3),
                      borderRadius: BorderRadius.circular(3),
                    ),
                    child: FractionallySizedBox(
                      alignment: Alignment.centerLeft,
                      widthFactor: progress,
                      child: Container(
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(3),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.white.withOpacity(0.5),
                              blurRadius: 4,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    _isPremium 
                        ? 'Toque para ver seus benefícios'
                        : '$progressPercent% para desbloquear',
                    style: TextStyle(
                      color: Colors.white.withOpacity(0.85),
                      fontSize: 11,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
            
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.2),
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Icon(
                Icons.arrow_forward_ios_rounded,
                color: Colors.white,
                size: 16,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title, IconData icon, Color color) {
    return Row(
      children: [
        // Ícone com glow sutil (Social Fandom - neon_icon_glow)
        Container(
          padding: const EdgeInsets.all(6),
          decoration: BoxDecoration(
            color: color.withOpacity(0.15),
            borderRadius: BorderRadius.circular(8),
            boxShadow: [
              BoxShadow(
                color: color.withOpacity(0.3),
                blurRadius: 8,
              ),
            ],
          ),
          child: Icon(icon, color: color, size: 18),
        ),
        const SizedBox(width: 10),
        Text(
          title,
          style: const TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.w700,
            color: Colors.white,
          ),
        ),
      ],
    );
  }

  Widget _buildDetailedStatsCard() {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: _bgColor,
        borderRadius: BorderRadius.circular(12), // Sharp corners (Gaming)
        border: Border.all(color: _goldAccent.withOpacity(0.3), width: 1),
      ),
      child: Row(
        children: [
          Expanded(
            child: _buildStatColumn(
              '🏆',
              '#${_rankPosition > 0 ? _rankPosition : '-'}',
              'Ranking',
              _goldAccent,
            ),
          ),
          Container(width: 1, height: 55, color: Colors.white.withOpacity(0.1)),
          Expanded(
            child: _buildStatColumn(
              '⭐',
              '${_user?.totalScore ?? 0}',
              'Pontos',
              _cyanNeon,
            ),
          ),
          Container(width: 1, height: 55, color: Colors.white.withOpacity(0.1)),
          Expanded(
            child: _buildStatColumn(
              '🎯',
              '${_calculateAccuracy()}%',
              'Precisão',
              _pinkAccent,
            ),
          ),
        ],
      ),
    );
  }

  int _calculateAccuracy() {
    if (_user == null || _user!.gamesPlayed == 0) return 0;
    final totalQuestions = _user!.gamesPlayed * 5;
    if (totalQuestions == 0) return 0;
    return ((_user!.correctAnswers / totalQuestions) * 100).round();
  }

  Widget _buildStatColumn(String emoji, String value, String label, Color color) {
    return Column(
      children: [
        Text(emoji, style: const TextStyle(fontSize: 24)),
        const SizedBox(height: 6),
        Text(
          value,
          style: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.w800,
            color: color,
          ),
        ),
        Text(
          label,
          style: TextStyle(
            fontSize: 11,
            color: Colors.white.withOpacity(0.6),
          ),
        ),
      ],
    );
  }

  Widget _buildAchievementsGrid() {
    final achievements = [
      {'emoji': '🎤', 'name': 'Primeiro Quiz', 'unlocked': (_user?.gamesPlayed ?? 0) >= 1, 'color': _pinkAccent},
      {'emoji': '🔥', 'name': '5 Jogos', 'unlocked': (_user?.gamesPlayed ?? 0) >= 5, 'color': const Color(0xFFFF4500)},
      {'emoji': '💎', 'name': '1000 Pts', 'unlocked': (_user?.totalScore ?? 0) >= 1000, 'color': _cyanNeon},
      {'emoji': '👑', 'name': 'Top 10', 'unlocked': _rankPosition > 0 && _rankPosition <= 10, 'color': _goldAccent},
      {'emoji': '⚡', 'name': 'Relâmpago', 'unlocked': false, 'color': const Color(0xFFFFD700)},
      {'emoji': '🌟', 'name': 'All-Star', 'unlocked': false, 'color': _purpleAccent},
    ];

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        mainAxisSpacing: 12,
        crossAxisSpacing: 12,
        childAspectRatio: 1,
      ),
      itemCount: achievements.length,
      itemBuilder: (context, index) {
        final achievement = achievements[index];
        final unlocked = achievement['unlocked'] as bool;
        final color = achievement['color'] as Color;
        
        return _buildAchievementItem(
          achievement['emoji'] as String,
          achievement['name'] as String,
          unlocked,
          color,
        );
      },
    );
  }

  Widget _buildAchievementItem(String emoji, String name, bool unlocked, Color color) {
    return Container(
      decoration: BoxDecoration(
        color: _bgColor,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: unlocked ? color.withOpacity(0.6) : Colors.white.withOpacity(0.1),
          width: unlocked ? 2 : 1,
        ),
        // Neon glow effect para itens desbloqueados (Social Fandom)
        boxShadow: unlocked
            ? [
                BoxShadow(
                  color: color.withOpacity(0.4),
                  blurRadius: 12,
                  spreadRadius: 0,
                ),
              ]
            : null,
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            emoji,
            style: TextStyle(
              fontSize: 28,
              color: unlocked ? null : Colors.grey,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            name,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w600,
              color: unlocked ? Colors.white : Colors.white.withOpacity(0.4),
            ),
          ),
          if (!unlocked) ...[
            const SizedBox(height: 2),
            Icon(
              Icons.lock_rounded,
              size: 12,
              color: Colors.white.withOpacity(0.3),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildKpopGroupsGrid() {
    final groups = [
      {'emoji': '💜', 'name': 'BTS', 'color': const Color(0xFF9933FF)},
      {'emoji': '🖤', 'name': 'BLACKPINK', 'color': _pinkAccent},
      {'emoji': '🍭', 'name': 'TWICE', 'color': const Color(0xFFFF6B81)},
      {'emoji': '💚', 'name': 'NCT', 'color': const Color(0xFF00FF7F)},
      {'emoji': '🐰', 'name': 'NewJeans', 'color': const Color(0xFF87CEEB)},
      {'emoji': '🦋', 'name': 'aespa', 'color': _purpleAccent},
    ];

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        mainAxisSpacing: 12,
        crossAxisSpacing: 12,
        childAspectRatio: 1,
      ),
      itemCount: groups.length,
      itemBuilder: (context, index) {
        final group = groups[index];
        final color = group['color'] as Color;
        
        return GestureDetector(
          onTap: () => context.push('/quiz?categoryId=${group['name']}'),
          child: Container(
            decoration: BoxDecoration(
              color: color.withOpacity(0.12),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: color.withOpacity(0.4),
                width: 2,
              ),
              // Neon glow sutil (Social Fandom - neon_icon_glow)
              boxShadow: [
                BoxShadow(
                  color: color.withOpacity(0.25),
                  blurRadius: 10,
                ),
              ],
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  group['emoji'] as String,
                  style: const TextStyle(fontSize: 30),
                ),
                const SizedBox(height: 6),
                Text(
                  group['name'] as String,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: color,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

/// Painter para efeito de confete/textura no header (Gaming theme - subtle_texture_overlay)
class ConfettiPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint();
    
    // Confete branco semi-transparente
    final confettiColors = [
      Colors.white.withOpacity(0.08),
      Colors.white.withOpacity(0.12),
      Colors.white.withOpacity(0.06),
      const Color(0xFFFFB84C).withOpacity(0.08), // Dourado sutil
    ];
    
    // Círculos e pequenos quadrados como confete
    for (int i = 0; i < 40; i++) {
      paint.color = confettiColors[i % confettiColors.length];
      
      final x = (i * 53) % size.width;
      final y = (i * 37) % size.height;
      final radius = 2.0 + (i % 6);
      
      // Alternar entre círculos e quadrados
      if (i % 3 == 0) {
        canvas.drawRect(
          Rect.fromCenter(center: Offset(x, y), width: radius * 2, height: radius * 2),
          paint,
        );
      } else {
        canvas.drawCircle(Offset(x, y), radius, paint);
      }
    }
    
    // Adicionar algumas linhas diagonais sutis
    paint.color = Colors.white.withOpacity(0.03);
    paint.strokeWidth = 1;
    for (int i = 0; i < 5; i++) {
      final startX = (i * 100).toDouble();
      canvas.drawLine(
        Offset(startX, 0),
        Offset(startX + 200, size.height),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
