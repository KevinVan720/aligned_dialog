import 'package:aligned_dialog/aligned_dialog.dart';
import 'package:flutter/material.dart';

void main() => runApp(const MyApp());

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'aligned_dialog example',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(colorSchemeSeed: Colors.teal),
      darkTheme: ThemeData(
        colorSchemeSeed: Colors.teal,
        brightness: Brightness.dark,
      ),
      home: const GalleryPage(),
    );
  }
}

/// Shows one example per card.
class GalleryPage extends StatelessWidget {
  const GalleryPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('aligned_dialog')),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 640),
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: const <Widget>[
              Example(
                title: 'Menu',
                description: 'Opens above the button if there is no space '
                    'below, and returns the choice.',
                child: MenuExample(),
              ),
              Example(
                title: 'Form',
                description: 'Stays above the keyboard.',
                child: FormExample(),
              ),
              Example(
                title: 'Profile card',
                description: 'Grows out of the avatar.',
                child: ProfileExample(),
              ),
              Example(
                title: 'Global dialog',
                description: 'Aligned to the screen, with its own transition.',
                child: GlobalExample(),
              ),
              DrawerExample(),
              // Close to the bottom of the screen, where it opens upwards.
              Example(
                title: 'Another menu',
                description: 'Scroll it to the bottom of the screen to see it '
                    'open above the button.',
                child: MenuExample(),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// A card with the [title] and [description] of an example next to its [child].
class Example extends StatelessWidget {
  const Example({
    super.key,
    required this.title,
    required this.description,
    required this.child,
  });

  final String title;
  final String description;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: <Widget>[
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(title, style: Theme.of(context).textTheme.titleMedium),
                  const SizedBox(height: 4),
                  Text(description),
                ],
              ),
            ),
            const SizedBox(width: 16),
            child,
          ],
        ),
      ),
    );
  }
}

/// The background of the dialogs. An aligned dialog only shows what its builder
/// returns, so it needs a [Material] for the background and the ink effects.
class DialogSurface extends StatelessWidget {
  const DialogSurface({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Material(
      elevation: 6,
      color: Theme.of(context).colorScheme.surface,
      borderRadius: BorderRadius.circular(12),
      clipBehavior: Clip.antiAlias,
      child: child,
    );
  }
}

/// A menu below a button. The dialog returns the item that was tapped.
class MenuExample extends StatefulWidget {
  const MenuExample({super.key});

  @override
  State<MenuExample> createState() => _MenuExampleState();
}

class _MenuExampleState extends State<MenuExample> {
  static const List<String> _orders = <String>['Name', 'Date', 'Size'];

  String _order = _orders.first;

  Future<void> _showMenu(BuildContext context) async {
    final String? order = await showAlignedDialog<String>(
      // The dialog is aligned to the widget of this context.
      context: context,
      // The top right corner of the menu goes on the bottom right corner of the
      // button, with a gap of 4 pixels.
      followerAnchor: Alignment.topRight,
      targetAnchor: Alignment.bottomRight,
      offset: const Offset(0, 4),
      flipOnOverflow: true,
      avoidOverflow: true,
      barrierColor: Colors.transparent,
      builder: (BuildContext context) => DialogSurface(
        child: SizedBox(
          width: 160,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              for (final String order in _orders)
                ListTile(
                  title: Text(order),
                  trailing: Icon(order == _order ? Icons.check : null),
                  onTap: () => Navigator.of(context).pop(order),
                ),
            ],
          ),
        ),
      ),
    );
    if (order != null && mounted) {
      setState(() => _order = order);
    }
  }

  @override
  Widget build(BuildContext context) {
    // The Builder provides the context of the button.
    return Builder(
      builder: (BuildContext context) => OutlinedButton.icon(
        onPressed: () => _showMenu(context),
        icon: const Icon(Icons.sort),
        label: Text(_order),
      ),
    );
  }
}

/// A dialog with a text field.
class FormExample extends StatelessWidget {
  const FormExample({super.key});

  Future<void> _showForm(BuildContext context) async {
    final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);
    final String? note = await showAlignedDialog<String>(
      context: context,
      followerAnchor: Alignment.topRight,
      targetAnchor: Alignment.topRight,
      avoidOverflow: true,
      builder: (BuildContext context) => const NoteForm(),
    );
    if (note != null && note.isNotEmpty) {
      messenger.showSnackBar(SnackBar(content: Text('Saved: $note')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return FilledButton(
      onPressed: () => _showForm(context),
      child: const Text('Add note'),
    );
  }
}

class NoteForm extends StatefulWidget {
  const NoteForm({super.key});

  @override
  State<NoteForm> createState() => _NoteFormState();
}

class _NoteFormState extends State<NoteForm> {
  final TextEditingController _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _save() => Navigator.of(context).pop(_controller.text);

  @override
  Widget build(BuildContext context) {
    return DialogSurface(
      child: SizedBox(
        width: 280,
        // The dialog is at most as tall as the space above the keyboard, so its
        // content has to scroll if it may not fit.
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: <Widget>[
              TextField(
                controller: _controller,
                autofocus: true,
                minLines: 3,
                maxLines: 5,
                decoration: const InputDecoration(
                  labelText: 'Note',
                  alignLabelWithHint: true,
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              FilledButton(onPressed: _save, child: const Text('Save')),
            ],
          ),
        ),
      ),
    );
  }
}

/// A dialog that grows out of its target.
class ProfileExample extends StatelessWidget {
  const ProfileExample({super.key});

  void _showProfile(BuildContext context) {
    showAlignedDialog<void>(
      context: context,
      followerAnchor: Alignment.topRight,
      targetAnchor: Alignment.bottomLeft,
      avoidOverflow: true,
      barrierColor: Colors.black12,
      duration: const Duration(milliseconds: 250),
      // This is added to the default fade. It is not in a transitionsBuilder,
      // because that one animates the whole page instead of the dialog.
      builder: (BuildContext context) => ScaleTransition(
        scale: ModalRoute.of(context)!.animation!.drive(
              CurveTween(curve: Curves.easeOutBack),
            ),
        alignment: Alignment.topRight,
        child: const DialogSurface(
          child: Padding(
            padding: EdgeInsets.all(16),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                CircleAvatar(radius: 28, child: Text('AL')),
                SizedBox(width: 16),
                Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text('Ada Lovelace'),
                    Text('ada@example.com'),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return IconButton(
      tooltip: 'Show the profile',
      onPressed: () => _showProfile(context),
      icon: const CircleAvatar(child: Text('AL')),
    );
  }
}

/// A dialog that is aligned to the screen.
class GlobalExample extends StatelessWidget {
  const GlobalExample({super.key});

  @override
  Widget build(BuildContext context) {
    return FilledButton.tonal(
      onPressed: () => showAlignedDialog<void>(
        context: context,
        isGlobal: true,
        followerAnchor: Alignment.bottomCenter,
        offset: const Offset(0, -24),
        transitionsBuilder: (
          BuildContext context,
          Animation<double> animation,
          Animation<double> secondaryAnimation,
          Widget child,
        ) {
          // The child fills the screen: this moves the dialog up by a fifth of
          // the height of the screen.
          return SlideTransition(
            position: animation
                .drive(CurveTween(curve: Curves.easeOutCubic))
                .drive(
                  Tween<Offset>(begin: const Offset(0, 0.2), end: Offset.zero),
                ),
            child: child,
          );
        },
        builder: (BuildContext context) => DialogSurface(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 8, 8),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                const Text('A new version is available.'),
                const SizedBox(width: 8),
                TextButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: const Text('Update'),
                ),
              ],
            ),
          ),
        ),
      ),
      child: const Text('Show'),
    );
  }
}

/// Drawers that slide in from each edge of the screen.
class DrawerExample extends StatelessWidget {
  const DrawerExample({super.key});

  void _showDrawer(BuildContext context, AxisDirection direction) {
    final bool isVertical = axisDirectionToAxis(direction) == Axis.vertical;

    showGlobalDrawer<void>(
      context: context,
      direction: direction,
      builder: (BuildContext context) => Material(
        child: SizedBox(
          width: isVertical ? double.infinity : 260,
          height: isVertical ? 220 : double.infinity,
          child: ListView(
            children: <Widget>[
              for (final (IconData icon, String title) in <(IconData, String)>[
                (Icons.inbox_outlined, 'Inbox'),
                (Icons.star_outline, 'Starred'),
                (Icons.delete_outline, 'Trash'),
              ])
                ListTile(
                  leading: Icon(icon),
                  title: Text(title),
                  onTap: () => Navigator.of(context).pop(),
                ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text('Drawers', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 4),
            const Text('They slide in from any edge, without a Scaffold.'),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: <Widget>[
                for (final AxisDirection direction in AxisDirection.values)
                  OutlinedButton(
                    onPressed: () => _showDrawer(context, direction),
                    child: Text(direction.name),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
