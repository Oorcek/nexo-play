
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  runApp(const NexoPlayApp());
}

const Color red = Color(0xFFE50914);
const Color bg = Color(0xFF080808);
const Color panel = Color(0xFF191919);

class NexoPlayApp extends StatelessWidget {
  const NexoPlayApp({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'NEXO PLAY BETA',
    debugShowCheckedModeBanner: false,
    theme: ThemeData.dark().copyWith(
      scaffoldBackgroundColor: bg,
      colorScheme: ColorScheme.fromSeed(
        seedColor: red,
        brightness: Brightness.dark,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: bg,
        elevation: 0,
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: const Color(0xFF101010),
        indicatorColor: red.withOpacity(.22),
        labelTextStyle: MaterialStateProperty.all(
          const TextStyle(fontSize: 11, fontWeight: FontWeight.w600),
        ),
      ),
    ),
    home: const MainShell(),
  );
}

class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int tab = 0;

  final pages = const [
    HomeScreen(),
    MoviesScreen(),
    SeriesScreen(),
    LiveScreen(),
    ProfileScreen(),
  ];

  @override
  Widget build(BuildContext context) => Scaffold(
    body: IndexedStack(index: tab, children: pages),
    bottomNavigationBar: NavigationBar(
      selectedIndex: tab,
      onDestinationSelected: (v) => setState(() => tab = v),
      destinations: const [
        NavigationDestination(
          icon: Icon(Icons.home_outlined),
          selectedIcon: Icon(Icons.home, color: Colors.white),
          label: 'Inicio',
        ),
        NavigationDestination(
          icon: Icon(Icons.movie_outlined),
          selectedIcon: Icon(Icons.movie, color: Colors.white),
          label: 'Películas',
        ),
        NavigationDestination(
          icon: Icon(Icons.video_library_outlined),
          selectedIcon: Icon(Icons.video_library, color: Colors.white),
          label: 'Series',
        ),
        NavigationDestination(
          icon: Icon(Icons.live_tv_outlined),
          selectedIcon: Icon(Icons.live_tv, color: Colors.white),
          label: 'TV en Vivo',
        ),
        NavigationDestination(
          icon: Icon(Icons.person_outline),
          selectedIcon: Icon(Icons.person, color: Colors.white),
          label: 'Mi perfil',
        ),
      ],
    ),
  );
}

class Brand extends StatelessWidget {
  const Brand({super.key});

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      const Text(
        'X',
        style: TextStyle(
          color: red,
          fontSize: 34,
          fontWeight: FontWeight.w900,
          height: 1,
        ),
      ),
      const SizedBox(width: 3),
      const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'NEXO',
            style: TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w900,
              letterSpacing: 2,
              height: 1,
            ),
          ),
          Text(
            'PLAY',
            style: TextStyle(
              color: red,
              fontSize: 12,
              fontWeight: FontWeight.w900,
              letterSpacing: 4,
            ),
          ),
        ],
      ),
    ],
  );
}

void _showDemo(BuildContext context, String title) {
  showDialog(
    context: context,
    builder: (_) => AlertDialog(
      backgroundColor: panel,
      title: Text(title),
      content: const Text(
        'NEXO PLAY BETA. '
        'La reproducción real estará disponible '
        'al conectar fuentes autorizadas.',
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Entendido'),
        ),
      ],
    ),
  );
}

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) => SafeArea(
    child: CustomScrollView(
      slivers: [
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 16),
            child: Row(
              children: [
                const Brand(),
                const Spacer(),
                IconButton(
                  onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const SearchScreen(),
                    ),
                  ),
                  icon: const Icon(Icons.search),
                ),
                IconButton(
                  onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const ProfileScreen(),
                    ),
                  ),
                  icon: const Icon(Icons.account_circle_outlined),
                ),
              ],
            ),
          ),
        ),
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: HeroBanner(
              onPlay: () => _showDemo(context, 'NEXO PLAY BETA'),
            ),
          ),
        ),
        const SliverToBoxAdapter(child: SectionTitle('Tendencias')),
        SliverToBoxAdapter(
          child: PosterRow(items: demoMovies),
        ),
        const SliverToBoxAdapter(
          child: SectionTitle('Continuar viendo'),
        ),
        SliverToBoxAdapter(
          child: PosterRow(items: demoSeries),
        ),
        const SliverToBoxAdapter(
          child: SectionTitle('Series populares'),
        ),
        SliverToBoxAdapter(
          child: PosterRow(items: demoSeries.reversed.toList()),
        ),
        const SliverToBoxAdapter(child: SizedBox(height: 18)),
      ],
    ),
  );
}

class HeroBanner extends StatelessWidget {
  final VoidCallback onPlay;

  const HeroBanner({super.key, required this.onPlay});

  @override
  Widget build(BuildContext context) => Container(
    height: 220,
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(16),
      gradient: const LinearGradient(
        colors: [
          Color(0xFF3A090D),
          Color(0xFF151515),
          Color(0xFF090909),
        ],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
      border: Border.all(color: red.withOpacity(.45)),
    ),
    child: Stack(
      children: [
        Positioned(
          right: -10,
          top: 15,
          child: Icon(
            Icons.movie_filter_outlined,
            size: 175,
            color: red.withOpacity(.13),
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              const Text(
                'NEXO PLAY ORIGINAL',
                style: TextStyle(
                  color: red,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 2,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Tu entretenimiento,\nen un solo lugar.',
                style: TextStyle(
                  fontSize: 25,
                  fontWeight: FontWeight.w900,
                  height: 1.08,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Películas • Series • TV en vivo',
                style: TextStyle(color: Colors.white70),
              ),
              const SizedBox(height: 13),
              FilledButton.icon(
                style: FilledButton.styleFrom(backgroundColor: red),
                onPressed: onPlay,
                icon: const Icon(Icons.play_arrow),
                label: const Text('Reproducir'),
              ),
            ],
          ),
        ),
      ],
    ),
  );
}

class SectionTitle extends StatelessWidget {
  final String title;

  const SectionTitle(this.title, {super.key});

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(16, 22, 16, 12),
    child: Text(
      title,
      style: const TextStyle(
        fontSize: 19,
        fontWeight: FontWeight.w800,
      ),
    ),
  );
}

const demoMovies = [
  ('Horizonte Rojo', 'Acción'),
  ('Misión Final', 'Suspenso'),
  ('Más allá del mar', 'Aventura'),
  ('Código Oscuro', 'Ciencia ficción'),
  ('El último viaje', 'Drama'),
];

const demoSeries = [
  ('Distrito 9', 'Temporada 1'),
  ('Mundos Ocultos', 'Temporada 2'),
  ('La señal', 'Temporada 1'),
  ('Zona Cero', 'Temporada 3'),
];

class PosterRow extends StatelessWidget {
  final List<(String, String)> items;

  const PosterRow({super.key, required this.items});

  @override
  Widget build(BuildContext context) => SizedBox(
    height: 164,
    child: ListView.separated(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      scrollDirection: Axis.horizontal,
      itemCount: items.length,
      separatorBuilder: (_, __) => const SizedBox(width: 11),
      itemBuilder: (c, i) => GestureDetector(
        onTap: () => Navigator.push(
          c,
          MaterialPageRoute(
            builder: (_) => DetailScreen(
              title: items[i].$1,
              subtitle: items[i].$2,
            ),
          ),
        ),
        child: SizedBox(
          width: 112,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Container(
                  width: 112,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(9),
                    gradient: LinearGradient(
                      colors: [
                        red.withOpacity(.55),
                        const Color(0xFF252525),
                        const Color(0xFF101010),
                      ],
                    ),
                  ),
                  child: const Center(
                    child: Icon(
                      Icons.play_circle_outline,
                      size: 38,
                      color: Colors.white70,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 7),
              Text(
                items[i].$1,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              Text(
                items[i].$2,
                style: const TextStyle(
                  color: Colors.white54,
                  fontSize: 11,
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

class MoviesScreen extends StatelessWidget {
  const MoviesScreen({super.key});

  @override
  Widget build(BuildContext context) => CatalogScreen(
    title: 'Películas',
    subtitle: 'Descubre películas para cada momento.',
    items: demoMovies,
  );
}

class SeriesScreen extends StatelessWidget {
  const SeriesScreen({super.key});

  @override
  Widget build(BuildContext context) => CatalogScreen(
    title: 'Series',
    subtitle: 'Temporadas y episodios para disfrutar.',
    items: demoSeries,
  );
}

class CatalogScreen extends StatelessWidget {
  final String title;
  final String subtitle;
  final List<(String, String)> items;

  const CatalogScreen({
    super.key,
    required this.title,
    required this.subtitle,
    required this.items,
  });

  @override
  Widget build(BuildContext context) => SafeArea(
    child: CustomScrollView(
      slivers: [
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Brand(),
                const SizedBox(height: 24),
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                Text(
                  subtitle,
                  style: const TextStyle(color: Colors.white60),
                ),
                const SizedBox(height: 15),
                Wrap(
                  spacing: 8,
                  children: [
                    'Todo',
                    'Acción',
                    'Drama',
                    'Comedia',
                    'Documental',
                  ].map((x) => Chip(
                    label: Text(x),
                    backgroundColor: panel,
                  )).toList(),
                ),
              ],
            ),
          ),
        ),
        SliverPadding(
          padding: const EdgeInsets.all(14),
          sliver: SliverGrid(
            delegate: SliverChildBuilderDelegate(
              (c, i) {
                final item = items[i % items.length];

                return GestureDetector(
                  onTap: () => Navigator.push(
                    c,
                    MaterialPageRoute(
                      builder: (_) => DetailScreen(
                        title: item.$1,
                        subtitle: item.$2,
                      ),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Container(
                          width: double.infinity,
                          decoration: const BoxDecoration(
                            borderRadius: BorderRadius.all(
                              Radius.circular(10),
                            ),
                            gradient: LinearGradient(
                              colors: [
                                Color(0xFF551016),
                                Color(0xFF202020),
                              ],
                            ),
                          ),
                          child: const Center(
                            child: Icon(
                              Icons.play_circle_outline,
                              size: 42,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        item.$1,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        item.$2,
                        style: const TextStyle(
                          color: Colors.white54,
                          fontSize: 11,
                        ),
                      ),
                    ],
                  ),
                );
              },
              childCount: 12,
            ),
            gridDelegate:
                const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 3,
              mainAxisSpacing: 14,
              crossAxisSpacing: 10,
              childAspectRatio: .62,
            ),
          ),
        ),
      ],
    ),
  );
}

class DetailScreen extends StatelessWidget {
  final String title;
  final String subtitle;

  const DetailScreen({
    super.key,
    required this.title,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Brand()),
    body: ListView(
      padding: const EdgeInsets.all(18),
      children: [
        Container(
          height: 260,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(15),
            gradient: const LinearGradient(
              colors: [Color(0xFF5B1018), Color(0xFF181818)],
            ),
          ),
          child: const Icon(
            Icons.movie_creation_outlined,
            size: 90,
            color: Colors.white70,
          ),
        ),
        const SizedBox(height: 20),
        Text(
          title,
          style: const TextStyle(
            fontSize: 27,
            fontWeight: FontWeight.w900,
          ),
        ),
        Text(
          subtitle,
          style: const TextStyle(color: Colors.white60),
        ),
        const SizedBox(height: 15),
        const Text(
          'Sinopsis de demostración. '
          'Ficha pendiente de información del catálogo autorizado.',
        ),
        const SizedBox(height: 20),
        FilledButton.icon(
          style: FilledButton.styleFrom(backgroundColor: red),
          onPressed: () => _showDemo(context, title),
          icon: const Icon(Icons.play_arrow),
          label: const Text('Reproducir'),
        ),
      ],
    ),
  );
}

class LiveScreen extends StatelessWidget {
  const LiveScreen({super.key});

  final channels = const [
    'NEXO Noticias',
    'NEXO Cine',
    'NEXO Deportes',
    'NEXO Familiar',
    'NEXO Documentales',
  ];

  @override
  Widget build(BuildContext context) => SafeArea(
    child: ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const Brand(),
        const SizedBox(height: 18),
        Container(
          height: 210,
          decoration: BoxDecoration(
            color: panel,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: red.withOpacity(.4)),
          ),
          child: const Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.live_tv, size: 65, color: red),
              SizedBox(height: 10),
              Text(
                'REPRODUCTOR EN VIVO',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              Text(
                'Señal BETA',
                style: TextStyle(color: Colors.white54),
              ),
            ],
          ),
        ),
        const SizedBox(height: 15),
        const Text(
          'Canal seleccionado',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
        ),
        const Text(
          'NEXO Noticias • Fuente de prueba',
          style: TextStyle(color: Colors.white60),
        ),
        const SectionTitle('Canales'),
        for (final c in channels)
          Card(
            color: panel,
            child: ListTile(
              leading: const CircleAvatar(
                backgroundColor: Color(0xFF3B1015),
                child: Icon(Icons.tv, color: red),
              ),
              title: Text(c),
              subtitle: const Text('Canal BETA'),
              trailing: const Icon(Icons.play_arrow, color: red),
              onTap: () => _showDemo(context, c),
            ),
          ),
        const SectionTitle('Guía de programación'),
        const ListTile(
          title: Text('Ahora'),
          subtitle: Text('Contenido BETA'),
        ),
        const ListTile(
          title: Text('Después'),
          subtitle: Text('Próximo programa'),
        ),
      ],
    ),
  );
}

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) => SafeArea(
    child: ListView(
      padding: const EdgeInsets.all(18),
      children: [
        const Brand(),
        const SizedBox(height: 30),
        const Text(
          '¿Quién está viendo?',
          style: TextStyle(fontSize: 25, fontWeight: FontWeight.w900),
        ),
        const SizedBox(height: 20),
        for (final p in ['Alex', 'Gamer', 'Niños', 'Familia'])
          ListTile(
            leading: CircleAvatar(
              backgroundColor: red.withOpacity(.2),
              child: const Icon(Icons.person, color: red),
            ),
            title: Text(p),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => _showDemo(context, 'Perfil $p'),
          ),
        const Divider(),
        ListTile(
          leading: const Icon(Icons.manage_accounts, color: red),
          title: const Text('Administrar perfiles'),
          onTap: () => _showDemo(context, 'Administrar perfiles'),
        ),
        ListTile(
          leading: const Icon(Icons.settings, color: red),
          title: const Text('Configuración'),
          onTap: () => _showDemo(context, 'Configuración'),
        ),
        ListTile(
          leading: const Icon(Icons.admin_panel_settings, color: red),
          title: const Text('Administración NEXO'),
          subtitle: const Text('Administración privada BETA'),
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => const AdminScreen(),
            ),
          ),
        ),
      ],
    ),
  );
}

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  String q = '';

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Buscar en NEXO PLAY')),
    body: Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          TextField(
            autofocus: true,
            onChanged: (v) => setState(() => q = v),
            decoration: InputDecoration(
              hintText: 'Películas, series...',
              prefixIcon: const Icon(Icons.search),
              filled: true,
              fillColor: panel,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide.none,
              ),
            ),
          ),
          const SizedBox(height: 18),
          Expanded(
            child: ListView(
              children: [...demoMovies, ...demoSeries]
                  .where((x) =>
                      q.isEmpty ||
                      x.$1.toLowerCase().contains(q.toLowerCase()))
                  .map((x) => ListTile(
                        leading: const Icon(Icons.movie, color: red),
                        title: Text(x.$1),
                        subtitle: Text(x.$2),
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => DetailScreen(
                              title: x.$1,
                              subtitle: x.$2,
                            ),
                          ),
                        ),
                      ))
                  .toList(),
            ),
          ),
        ],
      ),
    ),
  );
}

class AdminScreen extends StatelessWidget {
  const AdminScreen({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Administración NEXO')),
    body: ListView(
      padding: const EdgeInsets.all(18),
      children: [
        const Text(
          'Panel de administración',
          style: TextStyle(fontSize: 24, fontWeight: FontWeight.w900),
        ),
        const Text(
          'NEXO PLAY BETA: panel de administración.',
          style: TextStyle(color: Colors.white60),
        ),
        const SizedBox(height: 18),
        for (final item in [
          ('Agregar película', Icons.movie),
          ('Agregar serie', Icons.video_library),
          ('Agregar canal', Icons.live_tv),
          ('Proveedores / SoFast', Icons.cloud_sync),
          ('Categorías', Icons.category),
          ('Estado de reproducción', Icons.monitor_heart),
        ])
          Card(
            color: panel,
            child: ListTile(
              leading: Icon(item.$2, color: red),
              title: Text(item.$1),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => _showDemo(context, item.$1),
            ),
          ),
        const SizedBox(height: 12),
        const Text(
          'La conexión de proveedores, autenticación de administrador '
          'y almacenamiento seguro se implementarán en las siguientes etapas.',
          style: TextStyle(color: Colors.white54),
        ),
      ],
    ),
  );
}
