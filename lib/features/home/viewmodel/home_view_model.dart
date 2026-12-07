import 'package:flutter/foundation.dart';
import '../../../core/utils/date_formatter.dart' show toWib;
import '../../../core/utils/date_only.dart';
import '../../../data/models/creator_model.dart';
import '../../../data/models/pickup_holidays_model.dart';
import '../../../data/models/pickup_slot.dart';
import '../../../data/models/product_model.dart';
import '../../../data/models/review_model.dart';
import '../../../data/repositories/catalog_repositories.dart';
import '../../../data/repositories/slot_repository.dart';

/// Status pickup hari ini.
/// - [unknown]: jadwal belum ada atau gagal dimuat; kartu tampil dengan teks umum.
/// - [open]: bukan hari libur dan masih ada slot yang bisa dipesan.
/// - [closed]: toko libur hari ini.
/// - [ended]: semua slot hari ini sudah lewat.
/// - [full]: slot belum lewat, tapi tidak ada yang bisa dipesan (penuh/ditutup).
enum PickupOpenState { unknown, open, closed, ended, full }

class HomeViewModel extends ChangeNotifier {
  HomeViewModel({
    required ProductRepository products,
    required ArtisanRepository artisans,
    required ReviewRepository reviews,
    SlotRepository? slots,
  })  : _productsRepository = products,
        _artisansRepository = artisans,
        _reviewsRepository = reviews,
        _slotsRepository = slots;

  final ProductRepository _productsRepository;
  final ArtisanRepository _artisansRepository;
  final ReviewRepository _reviewsRepository;
  final SlotRepository? _slotsRepository;

  /// Rentang jadwal libur yang dimuat, dihitung dari hari ini (WIB).
  static const int _pickupLookaheadDays = 14;
  static const int _productRailLimit = 8;
  static const int _creatorRailLimit = 6;
  PickupHolidays? _pickupHolidays;
  DateTime? _pickupToday;
  List<PickupSlot>? _pickupSlots;

  List<ProductModel> _products = [];
  List<CreatorModel> _creators = [];
  CreatorModel? _officialStore;
  bool _isLoading = false;
  bool _disposed = false;
  String? _errorMessage;
  double _storeRating = 0;
  int _storeReviewTotal = 0;
  List<ReviewModel> _storeReviews = [];

  List<ProductModel> get products => _products;
  List<CreatorModel> get creators => _creators;
  CreatorModel? get officialStore => _officialStore;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  double get storeRating => _storeRating;
  int get storeReviewTotal => _storeReviewTotal;
  List<ReviewModel> get storeReviews => _storeReviews;

  PickupOpenState get pickupState {
    final holidays = _pickupHolidays;
    final today = _pickupToday;
    if (holidays == null || today == null) return PickupOpenState.unknown;
    if (holidays.infoFor(today) != null) return PickupOpenState.closed;
    final slots = _pickupSlots;
    // Slot gagal dimuat: hanya diketahui hari ini bukan libur, tidak cukup untuk
    // menyatakan ada pickup, jadi kartu memakai teks umum.
    if (slots == null) return PickupOpenState.unknown;
    // Tidak ada slot aktif sama sekali: tidak ada yang bisa diklaim.
    if (slots.isEmpty) return PickupOpenState.unknown;
    if (slots.every((slot) => slot.isPast)) return PickupOpenState.ended;
    if (!slots.any((slot) => slot.bookable)) return PickupOpenState.full;
    return PickupOpenState.open;
  }

  List<PickupSlot>? get pickupSlots => _pickupSlots;

  /// Rentang slot yang masih bisa dipesan hari ini, mis. "14.00 sampai 17.00".
  /// Null bila slot tidak diketahui atau tidak ada yang bisa dipesan.
  String? get pickupSlotsLabel {
    final slots = _pickupSlots;
    if (slots == null) return null;
    final times = slots
        .where((slot) => slot.bookable)
        .map((slot) => slot.time.replaceFirst(':', '.'))
        .toList()
      ..sort();
    if (times.isEmpty) return null;
    return times.first == times.last
        ? times.first
        : '${times.first} sampai ${times.last}';
  }

  /// Alasan libur hari ini; null bila toko tidak libur atau data belum ada.
  HolidayInfo? get pickupClosedInfo {
    final holidays = _pickupHolidays;
    final today = _pickupToday;
    if (holidays == null || today == null) return null;
    return holidays.infoFor(today);
  }

  /// Tanggal pickup terdekat setelah hari ini yang tidak libur, dalam rentang
  /// yang dimuat; null bila tidak ada.
  DateTime? get nextPickupDate {
    final holidays = _pickupHolidays;
    final today = _pickupToday;
    if (holidays == null || today == null) return null;
    for (var i = 1; i <= _pickupLookaheadDays; i++) {
      final day = today.add(Duration(days: i));
      if (holidays.infoFor(day) == null) return day;
    }
    return null;
  }

  /// Isi rak "Paling banyak diburu": produk yang stoknya belum habis, diurutkan
  /// skor 60% penjualan ternormalisasi + 40% rating, diambil [_productRailLimit].
  List<ProductModel> get recommendedProducts =>
      _rankProducts(_products.where((product) => !product.isOutOfStock))
          .take(_productRailLimit)
          .toList();

  /// Karya bercerita untuk beranda: produk ber-cerita dengan skor tertinggi.
  /// Diutamakan yang belum tampil di rekomendasi; null bila tidak ada cerita.
  ProductModel? get storyHighlight {
    final ranked = _rankProducts(_products.where(
        (product) => !product.isOutOfStock && _hasReadableStory(product)));
    if (ranked.isEmpty) return null;
    final shownIds = recommendedProducts.map((product) => product.id).toSet();
    for (final product in ranked) {
      if (!shownIds.contains(product.id)) return product;
    }
    return ranked.first;
  }

  static bool _hasReadableStory(ProductModel product) {
    final story = product.story;
    return story != null && story.body.trim().isNotEmpty;
  }

  /// Urutan yang sama untuk rekomendasi dan karya bercerita:
  /// skor 60% penjualan ternormalisasi + 40% rating.
  List<ProductModel> _rankProducts(Iterable<ProductModel> source) {
    final result = [...source];
    final maxSold = _products.fold<int>(
      0,
      (max, product) => product.soldCount > max ? product.soldCount : max,
    );
    result.sort((a, b) {
      final score =
          _productScore(b, maxSold).compareTo(_productScore(a, maxSold));
      if (score != 0) return score;
      final rating = b.rating.compareTo(a.rating);
      return rating != 0 ? rating : b.soldCount.compareTo(a.soldCount);
    });
    return result;
  }

  List<CreatorModel> get featuredCreators {
    final result = [..._creators];
    final maxSold = result.fold<int>(
        0, (max, creator) => creator.soldCount > max ? creator.soldCount : max);
    result.sort((a, b) {
      final scoreA = _creatorScore(a, maxSold);
      final scoreB = _creatorScore(b, maxSold);
      final score = scoreB.compareTo(scoreA);
      if (score != 0) return score;
      return b.rating.compareTo(a.rating);
    });
    return result.take(_creatorRailLimit).toList();
  }

  double _creatorScore(CreatorModel creator, int maxSold) {
    final salesScore = maxSold == 0 ? 0.0 : creator.soldCount / maxSold;
    final ratingScore = creator.rating.clamp(0.0, 5.0).toDouble() / 5;
    return salesScore * 0.6 + ratingScore * 0.4;
  }

  double _productScore(ProductModel product, int maxSold) {
    final salesScore = maxSold == 0 ? 0.0 : product.soldCount / maxSold;
    final ratingScore = product.rating.clamp(0.0, 5.0).toDouble() / 5;
    return salesScore * 0.6 + ratingScore * 0.4;
  }

  Future<void> init() async {
    if (_isLoading || _disposed) return;
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    try {
      await Future.wait<void>([
        _productsRepository.getProducts().then((result) {
          _products = result.items;
        }),
        _artisansRepository.getArtisans().then((result) {
          _creators = result.artisans;
          _officialStore = result.officialStore;
        }),
        _reviewsRepository.getStoreReviews().then((result) {
          _storeRating = result.rating;
          _storeReviewTotal = result.total;
          _storeReviews = result.reviews;
        }),
        _loadPickupStatus(),
      ]);
    } catch (error) {
      _errorMessage = error.toString();
      // Jangan mempertahankan hasil lama ketika pemuatan ulang gagal.
      // Data stale dapat terlihat seolah-olah masih berasal dari server aktif.
      _products = [];
      _creators = [];
      _officialStore = null;
      _storeRating = 0;
      _storeReviewTotal = 0;
      _storeReviews = [];
    } finally {
      _isLoading = false;
      if (!_disposed) notifyListeners();
    }
  }

  // Status toko tidak kritis: bila gagal, beranda tetap tampil normal dan
  // kartu pickup memakai teks umum. Sengaja tidak melempar error.
  Future<void> _loadPickupStatus() async {
    final repository = _slotsRepository;
    if (repository == null) return;
    final today = dateOnly(toWib(DateTime.now()));
    try {
      final holidays = await repository.getHolidays(
        today,
        today.add(const Duration(days: _pickupLookaheadDays)),
      );
      _pickupHolidays = holidays;
      _pickupToday = today;
    } catch (_) {
      _pickupHolidays = null;
      _pickupToday = null;
      _pickupSlots = null;
      return;
    }
    // Jam slot hari ini; kegagalan di sini tidak membatalkan status libur.
    try {
      final result = await repository.getSlots(today);
      _pickupSlots = result.slots;
    } catch (_) {
      _pickupSlots = null;
    }
  }

  Future<void> refresh() => init();

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
