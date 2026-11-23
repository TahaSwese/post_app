import 'bootstrap.dart';
import 'core/config/flavor/flavor_config.dart';

void main() async {
  FlavorConfig.initialize(
    flavor: Flavor.prod,
    baseUrl: 'https://jsonplaceholder.typicode.com',
  );
  await bootstrap();
}
