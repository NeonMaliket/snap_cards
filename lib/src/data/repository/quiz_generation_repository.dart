import 'package:snap_cards/src/data/entity/quiz_generation_entity.dart';
import 'package:spring_boot_starter_data/spring_boot_starter_data.dart';

abstract interface class QuizGenerationRepository
    implements ListCrudRepository<QuizGenerationEntity, String> {}
