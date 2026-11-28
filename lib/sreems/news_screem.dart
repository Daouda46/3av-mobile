import 'package:carousel_slider/carousel_slider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_staggered_animations/flutter_staggered_animations.dart';
import 'package:get/get.dart';
import 'package:smooth_page_indicator/smooth_page_indicator.dart';

import '../controllers/finance_controller.dart';
import '../model/carousel_slider.dart';
import '../pages/article_detail_page.dart';
import '../widgets/ui/ui.dart';

class NewsScreem extends StatefulWidget {
  const NewsScreem({super.key});

  @override
  State<NewsScreem> createState() => _NewsScreemState();
}

class _NewsScreemState extends State<NewsScreem> {
  final FinanceController _financeController = Get.put(FinanceController());
  int activeIndex = 0;
  late Future<List<CarouselSliderModel>> _slidersFuture;

  @override
  void initState() {
    super.initState();
    _slidersFuture = _loadSliders();
  }

  Future<List<CarouselSliderModel>> _loadSliders() async {
    await _financeController.getListeActualite();
    return _financeController.actualites;
  }

  Future<void> _refresh() async {
    final f = _loadSliders();
    setState(() => _slidersFuture = f);
    await f;
  }

  void _open(CarouselSliderModel item) {
    Navigator.push(context, MaterialPageRoute(builder: (_) => ArticleDetailPage(article: item)));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: RefreshIndicator(
        onRefresh: _refresh,
        edgeOffset: 120,
        child: CustomScrollView(
          physics: const AlwaysScrollableScrollPhysics(parent: BouncingScrollPhysics()),
          slivers: [
            SliverToBoxAdapter(
              child: Obx(() {
                final count = _financeController.actualites.length;
                return GradientHeader(
                  eyebrow: 'La vie de l\'amicale',
                  title: 'Actualités',
                  subtitle: count == 0 ? 'Restez informé' : '$count article${count > 1 ? 's' : ''} publié${count > 1 ? 's' : ''}',
                  actions: [
                    HeaderIconButton(icon: Icons.refresh_rounded, tooltip: 'Actualiser', onTap: _refresh),
                  ],
                );
              }),
            ),
            SliverToBoxAdapter(
              child: FutureBuilder<List<CarouselSliderModel>>(
                future: _slidersFuture,
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return _buildLoading();
                  }
                  final sliders = snapshot.data ?? const <CarouselSliderModel>[];
                  if (sliders.isEmpty) {
                    return EmptyState(
                      icon: Icons.newspaper_rounded,
                      title: 'Aucune actualité',
                      message: 'Les annonces et événements de l\'amicale apparaîtront ici.',
                      actionLabel: 'Actualiser',
                      onAction: _refresh,
                    );
                  }
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SectionHeader(
                        title: 'À la une',
                        padding: EdgeInsets.fromLTRB(20, 24, 20, 14),
                      ),
                      _buildCarousel(sliders),
                      const SectionHeader(
                        title: 'Toutes les actualités',
                        padding: EdgeInsets.fromLTRB(20, 28, 20, 14),
                      ),
                      _buildList(sliders),
                    ],
                  );
                },
              ),
            ),
            const SliverToBoxAdapter(child: SizedBox(height: 24)),
          ],
        ),
      ),
    );
  }

  // ── Carrousel ──────────────────────────────────────────────
  Widget _buildCarousel(List<CarouselSliderModel> sliders) {
    return Column(
      children: [
        CarouselSlider.builder(
          itemCount: sliders.length,
          itemBuilder: (context, index, _) => _FeaturedCard(item: sliders[index], onTap: () => _open(sliders[index])),
          options: CarouselOptions(
            height: 250,
            autoPlay: sliders.length > 1,
            autoPlayInterval: const Duration(seconds: 5),
            autoPlayCurve: Curves.easeOutCubic,
            enlargeCenterPage: true,
            enlargeFactor: 0.18,
            viewportFraction: 0.86,
            onPageChanged: (index, _) => setState(() => activeIndex = index),
          ),
        ),
        const SizedBox(height: 14),
        AnimatedSmoothIndicator(
          activeIndex: activeIndex,
          count: sliders.length,
          effect: const ExpandingDotsEffect(
            dotHeight: 8,
            dotWidth: 8,
            expansionFactor: 3.5,
            spacing: 6,
            activeDotColor: AppColors.primary,
            dotColor: AppColors.border,
          ),
        ),
      ],
    );
  }

  // ── Liste ──────────────────────────────────────────────────
  Widget _buildList(List<CarouselSliderModel> sliders) {
    return AnimationLimiter(
      child: ListView.separated(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        padding: const EdgeInsets.symmetric(horizontal: 20),
        itemCount: sliders.length,
        separatorBuilder: (_, __) => const SizedBox(height: 12),
        itemBuilder: (context, index) {
          final item = sliders[index];
          return AnimationConfiguration.staggeredList(
            position: index,
            duration: const Duration(milliseconds: 420),
            child: SlideAnimation(
              verticalOffset: 30,
              child: FadeInAnimation(
                child: AppCard(
                  onTap: () => _open(item),
                  padding: const EdgeInsets.all(10),
                  child: Row(
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(14),
                        child: NetImage(path: item.fichier, width: 96, height: 96),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const StatusChip(label: 'Actualité', color: AppColors.accent),
                            const SizedBox(height: 8),
                            Text(
                              item.title ?? 'Sans titre',
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: AppTheme.font(size: 15, weight: FontWeight.w700, height: 1.3),
                            ),
                            if ((item.description ?? '').isNotEmpty) ...[
                              const SizedBox(height: 4),
                              Text(
                                item.description!,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: AppTheme.font(size: 12, color: AppColors.body, weight: FontWeight.w400, height: 1.4),
                              ),
                            ],
                          ],
                        ),
                      ),
                      const SizedBox(width: 6),
                      const Icon(Icons.chevron_right_rounded, color: AppColors.muted),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildLoading() {
    return Shimmer(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 24, 20, 0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SkeletonBox(width: 120, height: 18),
            const SizedBox(height: 14),
            const SkeletonBox(height: 230, radius: 24),
            const SizedBox(height: 28),
            const SkeletonBox(width: 180, height: 18),
            const SizedBox(height: 14),
            ...List.generate(
              3,
              (_) => const Padding(
                padding: EdgeInsets.only(bottom: 12),
                child: SkeletonBox(height: 116, radius: 20),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FeaturedCard extends StatelessWidget {
  final CarouselSliderModel item;
  final VoidCallback onTap;
  const _FeaturedCard({required this.item, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 6),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(26),
          boxShadow: [
            BoxShadow(color: AppColors.primaryDeep.withOpacity(0.22), blurRadius: 24, offset: const Offset(0, 12)),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(26),
          child: Stack(
            fit: StackFit.expand,
            children: [
              NetImage(path: item.fichier),
              DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Colors.transparent, AppColors.primaryDeep.withOpacity(0.92)],
                    stops: const [0.35, 1.0],
                  ),
                ),
              ),
              Positioned(
                left: 18,
                right: 18,
                bottom: 18,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const StatusChip(label: 'À LA UNE', color: AppColors.accent, onDark: true),
                    const SizedBox(height: 10),
                    Text(
                      item.title ?? 'Sans titre',
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: AppTheme.font(size: 19, weight: FontWeight.w800, color: Colors.white, height: 1.25),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Text(
                          'Lire l\'article',
                          style: AppTheme.font(size: 13, weight: FontWeight.w600, color: Colors.white.withOpacity(0.85)),
                        ),
                        const SizedBox(width: 6),
                        Icon(Icons.arrow_forward_rounded, size: 16, color: Colors.white.withOpacity(0.85)),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
