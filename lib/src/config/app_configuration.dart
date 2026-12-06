import 'package:spring_boot_starter_flutter_ai/spring_boot_starter_flutter_ai.dart';

@Configuration()
class AppConfiguration {
  @Bean()
  IdGenerator idGenerator() => RandomIdGenerator();
}
