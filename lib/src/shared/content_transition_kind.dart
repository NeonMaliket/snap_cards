import 'package:flutter/widgets.dart';
import 'package:spring_boot_starter_flutter_scene/spring_boot_starter_flutter_scene.dart';

class ContentTransitionKind {
  const ContentTransitionKind(this.name);

  final String name;
}

abstract interface class TransitionKind {
  Widget build(Widget child, Animation<double> animation);
}

@Component()
class ContentTransitionKindRegistrar implements BeanFactoryPostProcessor {
  @override
  void postProcessBeanFactory(ConfigurableListableBeanFactory beanFactory) {
    for (final name
        in beanFactory.getBeanNamesForAnnotation<ContentTransitionKind>()) {
      ContentTransitions.register(
        beanFactory.findAnnotationOnBean<ContentTransitionKind>(name)!.name,
        (child, animation) => beanFactory
            .getBean<TransitionKind>(qualifier: name)
            .build(child, animation),
      );
    }
  }
}
