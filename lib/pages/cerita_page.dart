import 'package:flutter/material.dart';

class CeritaPage extends StatelessWidget {
  const CeritaPage({super.key});

  static const Color _bgPaper = Color(0xFFF6F7F4);
  static const Color _deepForest = Color(0xFF14452F);
  static const Color _darkForest = Color(0xFF0A2418);
  static const Color _goldAccent = Color(0xFFFFD54F);
  static const Color _inkBody = Color(0xFF4B6B5B);
  static const Color _borderWarm = Color(0xFFE1EAE4);

  Widget _buildStoryParagraph(String lead, String rest) {
    return RichText(
      text: TextSpan(
        style: const TextStyle(
          fontFamily: 'sans-serif',
          fontSize: 14,
          height: 1.65,
          color: _inkBody,
        ),
        children: [
          TextSpan(
            text: lead,
            style: const TextStyle(
              fontWeight: FontWeight.w700,
              color: _deepForest,
            ),
          ),
          TextSpan(text: rest),
        ],
      ),
    );
  }

  Widget _buildPhotoCard(String assetPath, double height) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(24),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          border: Border.all(color: _borderWarm),
          borderRadius: BorderRadius.circular(24),
        ),
        child: Image.asset(
          assetPath,
          height: height,
          width: double.infinity,
          fit: BoxFit.cover,
          errorBuilder: (_, __, ___) => Container(
            height: height,
            color: const Color(0xFFE8F5E9),
            alignment: Alignment.center,
            child: const Icon(
              Icons.storefront_outlined,
              size: 44,
              color: _deepForest,
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      color: _bgPaper,
      child: ListView(
        padding: const EdgeInsets.only(bottom: 32),
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.fromLTRB(20, 28, 20, 28),
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [_deepForest, _darkForest],
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: const [
                Text(
                  'CERITA KAMI',
                  style: TextStyle(
                    fontFamily: 'sans-serif',
                    fontSize: 11.5,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1.6,
                    color: _goldAccent,
                  ),
                ),
                SizedBox(height: 6),
                Text(
                  'Djowo Mbah Sum',
                  style: TextStyle(
                    fontFamily: 'Georgia',
                    fontSize: 34,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                    height: 1.15,
                  ),
                ),
                SizedBox(height: 10),
                Text(
                  'Dari dapur keluarga yang hangat hingga menjadi meja makan bersama di jalur menuju Baturraden — merawat rasa tengkleng Jawa yang jujur dan penuh kebersamaan.',
                  style: TextStyle(
                    fontFamily: 'sans-serif',
                    fontSize: 13.5,
                    height: 1.55,
                    color: Color(0xFFE6EFEA),
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 20, 16, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _buildPhotoCard('assets/resto/area-resto.jpeg', 220),
                const SizedBox(height: 22),
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(color: _borderWarm),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildStoryParagraph(
                        'Waroeng SR (Sedoeloer Rejeki)',
                        ' berawal pada tahun 2015 dari sebuah ruang sederhana di Jl. KS. Tubun No. 2B, Purwokerto Utara. Sejak hari pertama, semangatnya selalu sama: menyajikan masakan rumahan yang menenangkan, mengenyangkan, dan membuat siapa pun yang datang merasa seperti pulang ke rumah sendiri. Seiring langkah waktu dan makin ramainya keluarga serta rombongan yang mampir, waroeng ini berpindah ke tempat yang lebih luas dan lega di Jl. Raya Baturraden, Rempoah, Banyumas — agar obrolan panjang dan makan bersama bisa berlangsung tanpa terburu-buru.',
                      ),
                      const SizedBox(height: 16),
                      _buildStoryParagraph(
                        'Mbah Sum',
                        ' adalah sapaan penuh hormat untuk R.Ngt. Suminem, ibu pendiri yang berasal dari Yogyakarta. Dari beliaulah kepekaan meracik bumbu dan kesabaran mengolah bahan baku diwariskan. Resep tengkleng andalan di sini dimasak tanpa santan, tanpa minyak, dan tanpa pengawet — mengandalkan kuali tradisional serta rempah pilihan agar karakter kuah dan aromanya tetap terasa otentik dan ringan di lidah.',
                      ),
                      const SizedBox(height: 16),
                      _buildStoryParagraph(
                        'Tengkleng',
                        ' sendiri lahir sebagai sajian khas Jogja yang memadukan daging, jeroan, dan tulang dengan bumbu rempah yang meresap pekat. Di Waroeng SR, proses memasaknya tidak pernah diburu waktu: api dijaga, rempah dibiarkan menyatu perlahan, sampai setiap suapan menghadirkan kehangatan masakan tradisional yang jujur.',
                      ),
                      const SizedBox(height: 16),
                      _buildStoryParagraph(
                        'Komitmen 100% Halal',
                        ' terus kami jaga sembari melayani berbagai momen kebersamaan. Mulai dari aqiqah, arisan, hingga kumpul keluarga dan silaturahmi, semuanya bisa disiapkan melalui paket panggang maupun hantaran yang rapi untuk dibagikan ke orang-orang terdekat.',
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 18),
                _buildPhotoCard('assets/resto/resto-malam.jpeg', 190),
                const SizedBox(height: 14),
                _buildPhotoCard('assets/paket/aneka-lauk.jpeg', 190),
              ],
            ),
          ),
        ],
      ),
    );
  }
}