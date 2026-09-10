import 'dart:async';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/config/env_config.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/enums/store_enums.dart';
import '../../domain/entities/product_entity.dart';
import '../../domain/usecases/watch_catalog_usecase.dart';

EventTransformer<E> debounceEvent<E>(Duration duration) {
  return (events, mapper) {
    final controller = StreamController<E>.broadcast();
    Timer? timer;
    late StreamSubscription<E> sub;

    sub = events.listen(
      (event) {
        timer?.cancel();
        timer = Timer(duration, () {
          if (!controller.isClosed) controller.add(event);
        });
      },
      onError: controller.addError,
      onDone: () {
        timer?.cancel();
        controller.close();
      },
    );

    controller.onCancel = () async {
      timer?.cancel();
      await sub.cancel();
    };

    return controller.stream.asyncExpand(mapper);
  };
}

sealed class CatalogEvent extends Equatable {
  const CatalogEvent();

  @override
  List<Object?> get props => [];
}

class CatalogStarted extends CatalogEvent {
  const CatalogStarted();
}

class CatalogSearchChanged extends CatalogEvent {
  final String query;

  const CatalogSearchChanged(this.query);

  @override
  List<Object?> get props => [query];
}

class CatalogCategorySelected extends CatalogEvent {
  final String category;

  const CatalogCategorySelected(this.category);

  @override
  List<Object?> get props => [category];
}

class CatalogSortChanged extends CatalogEvent {
  final ProductSortOrder sortOrder;

  const CatalogSortChanged(this.sortOrder);

  @override
  List<Object?> get props => [sortOrder];
}

class CatalogFiltersReset extends CatalogEvent {
  const CatalogFiltersReset();
}

class CatalogState extends Equatable {
  final List<ProductEntity> products;
  final List<String> availableCategories;
  final String query;
  final String selectedCategory;
  final ProductSortOrder sortOrder;
  final bool isLoading;
  final bool isStaleCache;

  const CatalogState({
    this.products = const [],
    this.availableCategories = const [
      AppStrings.allCategories,
      'Diagnostics',
      'FMCG',
      'Devices',
      'Surgical',
      'Logistics',
    ],
    this.query = '',
    this.selectedCategory = AppStrings.allCategories,
    this.sortOrder = ProductSortOrder.relevance,
    this.isLoading = false,
    this.isStaleCache = false,
  });

  CatalogState copyWith({
    List<ProductEntity>? products,
    String? query,
    String? selectedCategory,
    ProductSortOrder? sortOrder,
    bool? isLoading,
    bool? isStaleCache,
  }) {
    return CatalogState(
      products: products ?? this.products,
      availableCategories: availableCategories,
      query: query ?? this.query,
      selectedCategory: selectedCategory ?? this.selectedCategory,
      sortOrder: sortOrder ?? this.sortOrder,
      isLoading: isLoading ?? this.isLoading,
      isStaleCache: isStaleCache ?? this.isStaleCache,
    );
  }

  @override
  List<Object?> get props => [
        products,
        availableCategories,
        query,
        selectedCategory,
        sortOrder,
        isLoading,
        isStaleCache,
      ];
}

class CatalogBloc extends Bloc<CatalogEvent, CatalogState> {
  final WatchCatalogUseCase _watchCatalog;

  CatalogBloc({
    required WatchCatalogUseCase watchCatalog,
    Duration? searchDebounce,
  })  : _watchCatalog = watchCatalog,
        super(const CatalogState()) {
    on<CatalogStarted>((_, emit) => _reload(emit, state.query, state.selectedCategory, state.sortOrder));
    on<CatalogSearchChanged>(
      (event, emit) => _reload(emit, event.query, state.selectedCategory, state.sortOrder),
      transformer: debounceEvent(searchDebounce ?? EnvConfig.searchDebounce),
    );
    on<CatalogCategorySelected>(
      (event, emit) => _reload(emit, state.query, event.category, state.sortOrder),
    );
    on<CatalogSortChanged>(
      (event, emit) => _reload(emit, state.query, state.selectedCategory, event.sortOrder),
    );
    on<CatalogFiltersReset>(
      (_, emit) => _reload(emit, '', AppStrings.allCategories, ProductSortOrder.relevance),
    );
  }

  Future<void> _reload(
    Emitter<CatalogState> emit,
    String query,
    String category,
    ProductSortOrder sortOrder,
  ) async {
    emit(
      state.copyWith(
        query: query,
        selectedCategory: category,
        sortOrder: sortOrder,
        isLoading: true,
      ),
    );
    await emit.forEach<CatalogBatchEntity>(
      _watchCatalog(query: query, category: category, sortOrder: sortOrder),
      onData: (res) => state.copyWith(
        products: res.items,
        isStaleCache: res.isFromStaleCache,
        isLoading: false,
      ),
    );
  }
}
