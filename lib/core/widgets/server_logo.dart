import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../features/auth/presentation/bloc/login_bloc.dart';

/// ইনস্টিটিউটের logo — সার্ভার (login API-র institute.logo) থেকে লোড হয়।
/// URL না থাকলে/লোড ফেল করলে বান্ডেল করা assets/images/logo.png দেখায়।
class ServerLogo extends StatelessWidget {
  final double size;
  final BoxFit fit;
  final Color? fallbackColor; // bundled asset tint (e.g., white on gradient)

  const ServerLogo({
    super.key,
    this.size = 40,
    this.fit = BoxFit.contain,
    this.fallbackColor,
  });

  @override
  Widget build(BuildContext context) {
    final url = context.select<LoginBloc, String?>(
      (b) => b.state.user?.instituteProfileUrl,
    );
    if (url != null && url.startsWith('http')) {
      return Image.network(
        url,
        width: size,
        height: size,
        fit: fit,
        errorBuilder: (_, __, ___) => _asset(),
        loadingBuilder: (context, child, progress) =>
            progress == null ? child : _asset(),
      );
    }
    return _asset();
  }

  Widget _asset() => Image.asset(
        'assets/images/logo.png',
        width: size,
        height: size,
        fit: fit,
        color: fallbackColor,
        errorBuilder: (_, __, ___) => Icon(
          Icons.school_rounded,
          size: size,
          color: fallbackColor ?? Colors.white,
        ),
      );
}
