import 'package:snap_cards/src/data/entity/quiz_entity.dart';
import 'package:spring_boot_starter_data/spring_boot_starter_data.dart';

abstract interface class QuizRepository
    implements ListCrudRepository<QuizEntity, String> {}
