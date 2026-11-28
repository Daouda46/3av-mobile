import 'package:carousel_slider/carousel_slider.dart';
import 'package:catalogue_3av/model/carousel_slider.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:smooth_page_indicator/smooth_page_indicator.dart';

import '../controllers/finance_controller.dart';
import '../widgets/ui/ui.dart';

class ArticleDetailPage extends StatefulWidget {
  final CarouselSliderModel article;

  const ArticleDetailPage({super.key, required this.article});

  @override
  State<ArticleDetailPage> createState() => _ArticleDetailPageState();
}

class _ArticleDetailPageState extends State<ArticleDetailPage> {
  final FinanceController _financeController = Get.put(FinanceController());
  int activeIndex = 0;
  late Future<void> _loadFuture;

  @override
  void initState() {
    super.initState();
    _loadFuture = _financeController.getDetailActualite(widget.article.id);
  }

  @override
  Widget build(BuildContext context) {
    final topInset = MediaQuery.of(context).padding.top;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: AppColors.surface,
        body: CustomScrollView(
          physics: const BouncingScrollPhysics(),
          slivers: [
            SliverAppBar(
              expandedHeight: 320 + topInset * 0.2,
              pinned: true,
              stretch: true,
              backgroundColor: AppColors.primaryDeep,
              foregroundColor: Colors.white,
              systemOverlayStyle: SystemUiOverlayStyle.light,
              leading: Padding(
                padding: const EdgeInsets.all(8),
                child: HeaderIconButton(
                  icon: Icons.arrow_back_ios_new_rounded,
                  onTap: () => Navigator.maybePop(context),
                ),
              ),
              flexibleSpace: FlexibleSpaceBar(
                stretchModes: const [StretchMode.zoomBackground],
                background: _buildGallery(),
              ),
            ),
            SliverToBoxAdapter(
              child: Container(
                transform: Matrix4.translationValues(0, -24, 0),
                decoration: const BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
                ),
                padding: const EdgeInsets.fromLTRB(22, 28, 22, 40),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const StatusChip(label: 'Actualité 3AV', color: AppColors.accent),
                    const SizedBox(height: 14),
                    Text(
                      widget.article.title ?? 'Sans titre',
                      style: AppTheme.font(size: 24, weight: FontWeight.w800, height: 1.25, letterSpacing: -0.5),
                    ),
                    const SizedBox(height: 18),
                    Container(height: 4, width: 48, decoration: BoxDecoration(
                      gradient: AppColors.accentGradient,
                      borderRadius: BorderRadius.circular(4),
                    )),
                    const SizedBox(height: 18),
                    Text(
                      (widget.article.description ?? '').isEmpty
                          ? 'Aucune description pour cet article.'
                          : widget.article.description!,
                      style: AppTheme.font(size: 16, color: AppColors.body, weight: FontWeight.w400, height: 1.75),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildGallery() {
    return FutureBuilder(
      future: _loadFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return NetImage(path: widget.article.fichier);
        }
        return Obx(() {
          final images = _financeController.detailActualite
              .map((e) => e.fichier ?? '')
              .where((f) => f.isNotEmpty)
              .toList();
          if (images.isEmpty && (widget.article.fichier ?? '').isNotEmpty) {
            images.add(widget.article.fichier!);
          }
          if (images.isEmpty) return const NetImage();

          return Stack(
            fit: StackFit.expand,
            children: [
              CarouselSlider.builder(
                itemCount: images.length,
                itemBuilder: (context, index, _) => SizedBox.expand(child: NetImage(path: images[index])),
                options: CarouselOptions(
                  height: double.infinity,
                  viewportFraction: 1,
                  autoPlay: images.length > 1,
                  autoPlayInterval: const Duration(seconds: 4),
                  onPageChanged: (index, _) => setState(() => activeIndex = index),
                ),
              ),
              IgnorePointer(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Colors.black.withOpacity(0.35),
                        Colors.transparent,
                        AppColors.primaryDeep.withOpacity(0.55),
                      ],
                      stops: const [0, 0.4, 1],
                    ),
                  ),
                ),
              ),
              if (images.length > 1)
                Positioned(
                  bottom: 40,
                  left: 0,
                  right: 0,
                  child: Center(
                    child: AnimatedSmoothIndicator(
                      activeIndex: activeIndex,
                      count: images.length,
                      effect: ExpandingDotsEffect(
                        dotHeight: 7,
                        dotWidth: 7,
                        activeDotColor: Colors.white,
                        dotColor: Colors.white.withOpacity(0.45),
                      ),
                    ),
                  ),
                ),
            ],
          );
        });
      },
    );
  }
}
