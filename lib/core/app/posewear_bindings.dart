import 'dart:async';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:dio/dio.dart';
import 'package:dio_cache_interceptor/dio_cache_interceptor.dart';
import 'package:get/get.dart';
import 'package:logger/logger.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../data/providers/generation_gateway.dart';
import '../platform/native_cutout_background_removal_service.dart';
import '../platform/device_result_export_repository.dart';
import '../../features/settings/data/dio_provider_model_catalog_repository.dart';
import '../../features/settings/data/shared_preferences_model_routing_repository.dart';
import '../../data/providers/photo_repository.dart';
import '../../data/providers/provider_repository.dart';
import '../../core/logging/dio_log_interceptor.dart';
import '../../features/gallery/controllers/gallery_controller.dart';
import '../../features/gallery/data/ai_costume_catalog_repository.dart';
import '../../features/gallery/data/combined_catalog_repository.dart';
import '../../features/gallery/data/posewear_catalog_repository.dart';
import '../../features/home/controllers/home_controller.dart';
import '../../features/settings/domain/appearance_repository.dart';
import '../../features/settings/controllers/provider_settings_controller.dart';
import '../../features/studio/controllers/studio_controller.dart';
import '../../features/studio/data/shared_preferences_studio_preferences_repository.dart';
import '../../features/studio/domain/background_removal_service.dart';
import '../../features/studio/domain/result_export_repository.dart';

class PoseWearBindings extends Bindings {
  PoseWearBindings({
    required this.preferences,
    required this.secureStorage,
    required this.appearanceRepository,
    required this.logger,
  });

  final SharedPreferences preferences;
  final FlutterSecureStorage secureStorage;
  final AppearanceRepository appearanceRepository;
  final Logger logger;

  @override
  void dependencies() {
    final providerRepository = LocalProviderRepository(
      preferences: preferences,
      secureStorage: secureStorage,
    );
    final modelRoutingRepository = SharedPreferencesModelRoutingRepository(
      preferences,
    );
    final providerModelDio = Dio(
      BaseOptions(
        connectTimeout: const Duration(seconds: 20),
        receiveTimeout: const Duration(seconds: 30),
      ),
    )..interceptors.add(DioLogInterceptor(logger));
    late final GalleryController galleryController;
    final providerSettings = ProviderSettingsController(
      providerRepository,
      logger,
      modelCatalogRepository: DioProviderModelCatalogRepository(
        dio: providerModelDio,
        logger: logger,
      ),
      modelRoutingRepository: modelRoutingRepository,
      onProfilesChanged: () =>
          galleryController.handleProviderConfigurationChanged(),
    );
    final photoRepository = LocalPhotoRepository(logger: logger);
    final generationGateway = DirectGenerationGateway(
      providerRepository: providerRepository,
      logger: logger,
    );
    final catalogDio =
        Dio(
            BaseOptions(
              connectTimeout: const Duration(seconds: 20),
              receiveTimeout: const Duration(seconds: 45),
            ),
          )
          ..interceptors.add(DioLogInterceptor(logger))
          ..interceptors.add(
            DioCacheInterceptor(
              options: CacheOptions(
                store: MemCacheStore(
                  maxSize: 16 * 1024 * 1024,
                  maxEntrySize: 3 * 1024 * 1024,
                ),
                policy: CachePolicy.request,
                hitCacheOnNetworkFailure: true,
                maxStale: const Duration(days: 7),
                priority: CachePriority.high,
              ),
            ),
          );
    final poseWearCatalogRepository = PoseWearCatalogRepository(catalogDio);
    final catalogRepository = CombinedCatalogRepository(
      sources: [
        CatalogRepositorySource(
          name: 'PoseWear',
          repository: poseWearCatalogRepository,
        ),
        CatalogRepositorySource(
          name: 'AI Costume',
          repository: AiCostumeCatalogRepository(catalogDio),
        ),
      ],
      imageRepository: poseWearCatalogRepository,
      logger: logger,
    );
    final backgroundRemovalService = NativeCutoutBackgroundRemovalService(
      logger,
    );
    unawaited(backgroundRemovalService.warmUp());
    galleryController = GalleryController(
      catalogRepository: catalogRepository,
      providerRepository: providerRepository,
      generationGateway: generationGateway,
      providerSettings: providerSettings,
      promptOptimizationGateway: generationGateway,
      backgroundRemovalService: backgroundRemovalService,
      logger: logger,
    );
    final studioPreferencesRepository =
        SharedPreferencesStudioPreferencesRepository(preferences);

    Get.put<Logger>(logger, permanent: true);
    Get.put<AppearanceRepository>(appearanceRepository, permanent: true);
    Get.put<ProviderRepository>(providerRepository, permanent: true);
    Get.put<ProviderSettingsController>(providerSettings, permanent: true);
    Get.put<HomeController>(HomeController(), permanent: true);
    Get.put<GalleryController>(galleryController, permanent: true);
    Get.put<PhotoRepository>(photoRepository, permanent: true);
    Get.put<BackgroundRemovalService>(
      backgroundRemovalService,
      permanent: true,
    );
    Get.put<GenerationGateway>(generationGateway, permanent: true);
    Get.put<ResultExportRepository>(
      DeviceResultExportRepository(logger),
      permanent: true,
    );
    Get.put<StudioController>(
      StudioController(
        generationGateway: generationGateway,
        photoRepository: photoRepository,
        resultExportRepository: Get.find<ResultExportRepository>(),
        preferencesRepository: studioPreferencesRepository,
        providerSettings: providerSettings,
        promptOptimizationGateway: generationGateway,
        backgroundRemovalService: backgroundRemovalService,
        logger: logger,
      ),
      permanent: true,
    );
  }
}
