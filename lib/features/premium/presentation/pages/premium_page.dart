import 'dart:async';
import 'package:flutter/material.dart';
import 'package:in_app_purchase/in_app_purchase.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_constants.dart';

/// Premium Page
/// Design: premium_easytranslate_ai
/// In-app purchase and premium features
class PremiumPage extends StatefulWidget {
  const PremiumPage({super.key});

  @override
  State<PremiumPage> createState() => _PremiumPageState();
}

class _PremiumPageState extends State<PremiumPage> {
  final List<PremiumPlan> _plans = [
    PremiumPlan(
      name: 'Monthly',
      price: '\$9.99',
      duration: '/month',
      popular: false,
      productId: 'com.easytranslate.premium.monthly',
    ),
    PremiumPlan(
      name: 'Yearly',
      price: '\$79.99',
      duration: '/year',
      popular: true,
      savings: 'Save 33%',
      productId: 'com.easytranslate.premium.yearly',
    ),
  ];

  bool _isProcessing = false;
  late StreamSubscription<List<PurchaseDetails>> _purchaseStream;

  @override
  void initState() {
    super.initState();
    _initInAppPurchase();
  }

  void _initInAppPurchase() {
    // Listen to purchase stream
    _purchaseStream = InAppPurchase.instance.purchaseStream.listen(
      _handlePurchaseUpdate,
      onError: (error) {
        _showError('Purchase error: $error');
      },
    );
  }

  void _handlePurchaseUpdate(List<PurchaseDetails> purchaseDetailsList) {
    for (var purchaseDetails in purchaseDetailsList) {
      if (purchaseDetails.status == PurchaseStatus.pending) {
        _showMessage('Processing your purchase...');
      } else if (purchaseDetails.status == PurchaseStatus.purchased ||
          purchaseDetails.status == PurchaseStatus.restored) {
        _showMessage('Thank you for subscribing to Premium!');
        // Complete the purchase
        InAppPurchase.instance.completePurchase(purchaseDetails);
        if (mounted) {
          setState(() => _isProcessing = false);
        }
      } else if (purchaseDetails.status == PurchaseStatus.error) {
        _showError('Purchase failed: ${purchaseDetails.error}');
        if (mounted) {
          setState(() => _isProcessing = false);
        }
      } else if (purchaseDetails.status == PurchaseStatus.canceled) {
        _showMessage('Purchase canceled');
        if (mounted) {
          setState(() => _isProcessing = false);
        }
      }
    }
  }

  Future<void> _subscribeToPlan(PremiumPlan plan) async {
    setState(() => _isProcessing = true);

    try {
      final productDetails = await _getProductDetails(plan.productId);
      if (productDetails == null) {
        _showError('Product not available');
        setState(() => _isProcessing = false);
        return;
      }

      final PurchaseParam purchaseParam = PurchaseParam(
        productDetails: productDetails,
      );

      await InAppPurchase.instance.buyNonConsumable(
        purchaseParam: purchaseParam,
      );
    } catch (e) {
      _showError('Failed to purchase: $e');
      setState(() => _isProcessing = false);
    }
  }

  Future<ProductDetails?> _getProductDetails(String productId) async {
    try {
      final ProductDetailsResponse response = await InAppPurchase.instance
          .queryProductDetails(<String>{productId});

      if (response.productDetails.isNotEmpty) {
        return response.productDetails.first;
      }
      return null;
    } catch (e) {
      _showError('Failed to load product: $e');
      return null;
    }
  }

  void _showMessage(String message) {
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: AppColors.success,
        ),
      );
    }
  }

  void _showError(String message) {
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: AppColors.error,
        ),
      );
    }
  }

  @override
  void dispose() {
    _purchaseStream.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppColors.textPrimary),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: const Text(
          'Go Premium',
          style: TextStyle(
            color: AppColors.textPrimary,
            fontSize: 18,
            fontWeight: FontWeight.w600,
          ),
        ),
        centerTitle: false,
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            // Header
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Unlock Premium Features',
                    style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Get unlimited translations and more',
                    style: TextStyle(
                      fontSize: 14,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),

            // Features List
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Premium Features',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 16),
                  for (final feature in AppConstants.premiumFeatures)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.check_circle,
                            color: AppColors.primary,
                            size: 24,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              feature,
                              style: const TextStyle(
                                fontSize: 14,
                                color: AppColors.textPrimary,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),

            const SizedBox(height: 32),

            // Pricing Plans
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Choose Your Plan',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 16),
                  for (final plan in _plans)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 16),
                      child: _buildPlanCard(plan),
                    ),
                ],
              ),
            ),

            // Restore Button
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
              child: TextButton(
                onPressed: _isProcessing ? null : () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Restore purchases coming soon')),
                  );
                },
                child: const Text(
                  'Restore Purchases',
                  style: TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 14,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPlanCard(PremiumPlan plan) {
    final isPopular = plan.popular;
    return Container(
      decoration: BoxDecoration(
        color: isPopular ? AppColors.primary.withValues(alpha: 0.1) : AppColors.surfaceCard,
        border: Border.all(
          color: isPopular ? AppColors.primary : AppColors.borderSlate700,
          width: isPopular ? 2 : 1,
        ),
        borderRadius: BorderRadius.circular(12),
      ),
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    plan.name,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  if (plan.savings != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 4),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.primary.withValues(alpha: 0.2),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          plan.savings!,
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: AppColors.primary,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
              if (isPopular)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.primary,
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: const Text(
                    'Most Popular',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text(
                plan.price,
                style: const TextStyle(
                  fontSize: 32,
                  fontWeight: FontWeight.bold,
                  color: AppColors.primary,
                ),
              ),
              const SizedBox(width: 4),
              Text(
                plan.duration,
                style: const TextStyle(
                  fontSize: 14,
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: _isProcessing ? null : () => _subscribeToPlan(plan),
              style: ElevatedButton.styleFrom(
                backgroundColor: isPopular ? AppColors.primary : Colors.transparent,
                foregroundColor: isPopular ? Colors.white : AppColors.primary,
                padding: const EdgeInsets.symmetric(vertical: 12),
                side: isPopular
                    ? null
                    : BorderSide(color: AppColors.primary, width: 2),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              child: _isProcessing
                  ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                      ),
                    )
                  : const Text(
                      'Subscribe',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
            ),
          ),
        ],
      ),
    );
  }
}

class PremiumPlan {
  final String name;
  final String price;
  final String duration;
  final bool popular;
  final String? savings;
  final String productId;

  PremiumPlan({
    required this.name,
    required this.price,
    required this.duration,
    required this.popular,
    this.savings,
    required this.productId,
  });
}
