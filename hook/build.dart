import 'package:hooks/hooks.dart';
import 'package:spring_boot_starter_flutter_scene/build_hooks.dart';

void main(List<String> args) async {
  await build(args, (input, output) async {
    await buildSceneAssets(
      buildInput: input,
      buildOutput: output,
      shaders: {
        ...unlitSceneShaders,
        'SkyboxVertex',
        'BillboardVertex',
        'SpriteFragment',
      },
    );
  });
}
