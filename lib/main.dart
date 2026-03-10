// Import Flutter's Material Design widget library.
// This gives access to all UI components like Scaffold, Row, Column, Text, etc.
import 'package:flutter/material.dart';

// Entry point of the Flutter application.
// runApp() inflates the given widget and attaches it to the screen.
void main() {
  runApp(const MyApp());
}

// MyApp is the root widget of the entire application.
// It extends StatelessWidget because it holds no mutable state — it just
// configures the app theme and declares which screen to show first.
class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    // MaterialApp sets up navigation, theming, and app-level configuration.
    return MaterialApp(
      // The title shown in the OS task-switcher.
      title: 'Curtivo — Flutter',

      // Start with Flutter's built-in dark theme and then customise it.
      theme: ThemeData.dark().copyWith(
        // Deep dark teal used as the default Scaffold background colour.
        scaffoldBackgroundColor: const Color(0xFF071217),

        // Override the primary accent colour with Spotify-style green.
        colorScheme: ColorScheme.dark(primary: const Color(0xFF1DB954)),

        // Apply the 'Inter' font to all text across the app.
        textTheme: ThemeData.dark().textTheme.apply(fontFamily: 'Inter'),
      ),

      // Hide the red "DEBUG" banner that Flutter shows in development mode.
      debugShowCheckedModeBanner: false,

      // The first (and only) screen the user sees when the app starts.
      home: const HomePage(),
    );
  }
}

// HomePage is the main screen widget.
// It uses StatefulWidget because it owns mutable state (playing, following,
// currentIndex) that can change and trigger a UI rebuild when updated.
class HomePage extends StatefulWidget {
  const HomePage({super.key});

  // Creates the private State object that holds and manages the mutable data.
  @override
  State<HomePage> createState() => _HomePageState();
}

// _HomePageState holds all the runtime state for HomePage and builds its UI.
class _HomePageState extends State<HomePage> {
  // Tracks whether music is currently playing.
  // Used to toggle the play/pause icon in the bottom player bar.
  bool playing = false;

  // Tracks whether the user is following the current playlist.
  // Switches the Follow button label to "Following" when true.
  bool following = false;

  // Index of the currently selected/active track in the items list.
  int currentIndex = 0;

  // Generate a list of 18 mock track objects used to populate the grid and
  // the bottom player.  Each item is a Map with id, title, artist, and a
  // placeholder image URL from picsum.photos (unique per seed).
  final items = List.generate(18, (i) => {
        'id': i + 1,
        'title': 'Track ${i + 1}',       // e.g. "Track 1", "Track 2", …
        'sub': 'Artist ${i + 1}',         // e.g. "Artist 1", "Artist 2", …
        // picsum.photos returns a deterministic 400×400 image for each seed.
        'img': 'https://picsum.photos/seed/album${i + 1}/400/400'
      });

  // Placeholder method — would normally update currentIndex and start playback.
  // Currently disabled; no state is changed when called.
  void playItem(int index) {
    // Functionality disabled
  }

  // build() describes the visual structure of the screen.
  // It is called every time setState() is invoked, re-rendering changed parts.
  @override
  Widget build(BuildContext context) {
    // Check if the screen is wider than 900 logical pixels.
    // When true, the sidebar is shown alongside the main content (desktop layout).
    // When false, only the main content is shown (mobile/tablet layout).
    final isWide = MediaQuery.of(context).size.width > 900;

    return Scaffold(
      body: SafeArea(
        // SafeArea adds padding to avoid OS chrome (status bar, notch, etc.).
        child: Row(
          children: [
            // Conditionally render the sidebar only on wide screens.
            if (isWide) _buildSidebar(),

            // Expanded makes the main content area fill all remaining width.
            Expanded(
              child: Column(
                children: [
                  // Top search / greeting bar.
                  _buildTopbar(),

                  // The scrollable grid of track cards fills the rest of the height.
                  Expanded(child: _buildContent()),
                ],
              ),
            ),
          ],
        ),
      ),

      // The fixed player bar rendered at the very bottom of the screen,
      // outside the scrollable body so it is always visible.
      bottomNavigationBar: _buildPlayer(),
    );
  }

  // _buildSidebar() returns the left navigation panel shown on wide screens.
  Widget _buildSidebar() {
    return Container(
      width: 240, // Fixed sidebar width in logical pixels.
      margin: const EdgeInsets.all(12),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12), // Rounded corners.

        // A subtle top-to-bottom gradient creates depth on the panel surface.
        gradient: const LinearGradient(
          colors: [Color(0x0FFFFFFF), Colors.transparent], // Near-transparent white → fully transparent.
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ),

        // Solid dark background behind the gradient.
        color: const Color(0xFF121416),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start, // Align items to the left.
        children: [
          // App / greeting header at the top of the sidebar.
          Text(
            'Welcome',
            style: TextStyle(
              color: Theme.of(context).colorScheme.primary, // Accent green.
              fontWeight: FontWeight.w800,
              fontSize: 20,
            ),
          ),
          const SizedBox(height: 12), // Vertical spacer.

          // Navigation items — "Home" is marked as active (highlighted white).
          _navItem('Home', active: true),
          _navItem('Search'),
          _navItem('Your Library'),

          // A faint dividing line between main nav and secondary nav.
          const Divider(color: Color(0x1AFFFFFF)), // 10 % white opacity.

          _navItem('Liked Songs'),
          _navItem('Made for You'),

          // Spacer pushes the footer text to the very bottom of the sidebar.
          const Spacer(),

          // Footer label showing the logged-in user.
          Text(
            'Logged in as you',
            style: TextStyle(color: Color.fromRGBO(255, 255, 255, 0.7), fontSize: 12),
          ),
        ],
      ),
    );
  }

  // _navItem() is a reusable helper that builds a single sidebar navigation link.
  // [title]  — the label to display.
  // [active] — when true the text is full white; otherwise it is 70 % white.
  Widget _navItem(String title, {bool active = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6.0), // Space between items.
      child: Text(
        title,
        style: TextStyle(
          // Active items are fully white; inactive items are slightly dimmed.
          color: active ? Colors.white : Colors.white70,
        ),
      ),
    );
  }

  // _buildTopbar() returns the horizontal bar at the top of the main area.
  // It contains a fake search field on the left and a greeting on the right.
  Widget _buildTopbar() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 12.0),
      child: Row(
        // Space the search field and the greeting text at opposite ends.
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // Left side — pill-shaped fake search input (no real functionality yet).
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                decoration: BoxDecoration(
                  color: const Color(0xFF121416),
                  // A very large border radius turns the container into a pill shape.
                  borderRadius: BorderRadius.circular(999),
                ),
                child: const Text(
                  'Search artists, songs, or podcasts',
                  style: TextStyle(color: Colors.white70),
                ),
              ),
            ],
          ),

          // Right side — static welcome/greeting message.
          Text(
            'Welcome back — enjoy your music',
            style: TextStyle(color: Colors.white70),
          ),
        ],
      ),
    );
  }

  // _buildContent() returns the main scrollable area:
  //   - A "hero" section with the current playlist's art and metadata at the top.
  //   - A 4-column grid of track cards below.
  Widget _buildContent() {
    // Retrieve the currently highlighted track from the items list.
    final current = items[currentIndex];

    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Container(
        decoration: BoxDecoration(borderRadius: BorderRadius.circular(12)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [

            // ── HERO SECTION ────────────────────────────────────────────────
            // Displays a large album/playlist cover on the left and
            // the playlist name, description, and action buttons on the right.
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // ClipRRect clips the image into rounded corners.
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: Image.network(
                    current['img'] as String, // URL of the currently selected track's art.
                    width: 140,
                    height: 140,
                    fit: BoxFit.cover, // Scale image to fill the box without distortion.
                  ),
                ),
                const SizedBox(width: 16), // Horizontal gap between image and text.

                // Expanded lets the text column take the remaining horizontal space.
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Playlist name.
                      Text(
                        'Chill',
                        style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
                      ),
                      const SizedBox(height: 6),

                      // Playlist description / metadata.
                      Text(
                        'A calm selection — Updated daily • 45 songs',
                        style: TextStyle(color: Colors.white70),
                      ),
                      const SizedBox(height: 8),

                      // Action buttons row.
                      Row(
                        children: [
                          // Follow / Following toggle button.
                          // onPressed is null (disabled) — wire up setState to enable it.
                          OutlinedButton(
                            onPressed: null,
                            child: Text(following ? 'Following' : 'Follow'),
                          ),
                          const SizedBox(width: 8),

                          // Play button styled with the primary green accent.
                          ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Theme.of(context).colorScheme.primary,
                              foregroundColor: Colors.black, // Black label for contrast.
                            ),
                            onPressed: null, // Disabled — no playback logic yet.
                            child: const Text('Play'),
                          ),
                        ],
                      )
                    ],
                  ),
                )
              ],
            ),

            const SizedBox(height: 16), // Gap between hero and the grid.

            // ── TRACK GRID ──────────────────────────────────────────────────
            // A scrollable 4-column grid that lists all 18 mock tracks.
            Expanded(
              child: GridView.builder(
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 4,       // Always show 4 columns.
                  childAspectRatio: 0.75,  // Each card is taller than it is wide.
                  crossAxisSpacing: 12,    // Horizontal gap between cards.
                  mainAxisSpacing: 12,     // Vertical gap between cards.
                ),
                itemCount: items.length, // Total number of cards to render (18).

                // itemBuilder is called once per card and returns the card widget.
                itemBuilder: (context, index) {
                  final item = items[index]; // Get the track data for this card.

                  return Container(
                    decoration: BoxDecoration(
                      color: const Color(0xFF121416), // Dark card background.
                      borderRadius: BorderRadius.circular(12),
                    ),
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Track art — fills the card width with rounded top corners.
                        ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: Image.network(
                            item['img'] as String,
                            height: 120,
                            width: double.infinity, // Stretch to full card width.
                            fit: BoxFit.cover,
                          ),
                        ),
                        const SizedBox(height: 8),

                        // Track title in semi-bold white.
                        Text(
                          item['title'] as String,
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                        const SizedBox(height: 4),

                        // Artist name in smaller, dimmed text.
                        Text(
                          item['sub'] as String,
                          style: TextStyle(color: Colors.white70, fontSize: 12),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  // _buildPlayer() returns the persistent bottom player bar.
  // It shows the current track's art + info on the left, playback controls in
  // the centre, and extra action buttons (like/shuffle) on the right.
  Widget _buildPlayer() {
    // Retrieve the currently active track to show its details in the player.
    final current = items[currentIndex];

    return Container(
      // Add margins so the bar floats above the very edge of the screen.
      margin: const EdgeInsets.fromLTRB(12, 0, 12, 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Color.fromRGBO(0, 0, 0, 0.6), // 60 % opaque black for a frosted look.
        borderRadius: BorderRadius.circular(12),
      ),
      height: 88, // Fixed height for the player bar.
      child: Row(
        children: [

          // ── LEFT: Track thumbnail + title/artist ──────────────────────────
          Row(
            children: [
              // Small rounded thumbnail of the current track.
              ClipRRect(
                borderRadius: BorderRadius.circular(6),
                child: Image.network(
                  current['img'] as String,
                  width: 60,
                  height: 60,
                  fit: BoxFit.cover,
                ),
              ),
              const SizedBox(width: 12),

              // Track title and artist stacked vertically.
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    current['title'] as String,
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    current['sub'] as String,
                    style: TextStyle(color: Colors.white70, fontSize: 12),
                  ),
                ],
              )
            ],
          ),

          const SizedBox(width: 16), // Gap between track info and controls.

          // ── CENTRE: Playback controls + progress bar ──────────────────────
          // Expanded makes this section fill all remaining horizontal space
          // so the controls appear centred between the track info and the
          // action icons.
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Skip-previous, play/pause, and skip-next icon buttons.
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    // Skip to the previous track.
                    IconButton(onPressed: null, icon: const Icon(Icons.skip_previous)),

                    // Play/Pause — icon switches based on the [playing] state variable.
                    IconButton(
                      onPressed: null, // Disabled — wire up setState to enable.
                      icon: Icon(playing ? Icons.pause : Icons.play_arrow),
                      color: Colors.white,
                      iconSize: 28, // Slightly larger than the skip buttons.
                    ),

                    // Skip to the next track.
                    IconButton(onPressed: null, icon: const Icon(Icons.skip_next)),
                  ],
                ),
                const SizedBox(height: 8),

                // Progress bar showing playback position (static 24 % for now).
                // [value] ranges from 0.0 (start) to 1.0 (end).
                LinearProgressIndicator(
                  value: 0.24, // Hard-coded to 24 % — replace with real position.
                  color: Theme.of(context).colorScheme.primary, // Green fill.
                  backgroundColor: Colors.white12, // Dark track behind the fill.
                ),
              ],
            ),
          ),

          // ── RIGHT: Like and shuffle action buttons ───────────────────────
          Row(
            children: [
              // Like / favourite the current track.
              IconButton(onPressed: null, icon: const Icon(Icons.favorite_border)),

              // Toggle shuffle mode.
              IconButton(onPressed: null, icon: const Icon(Icons.shuffle)),
            ],
          )
        ],
      ),
    );
  }
}
