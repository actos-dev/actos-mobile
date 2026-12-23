import 'package:material_ui/material_ui.dart';

import 'feed_api.dart';
import 'strings.dart';

class FeedPage extends StatefulWidget {
  const FeedPage({super.key, required this.api});
  final FeedApi api;

  @override
  State<FeedPage> createState() => _FeedPageState();
}

class _FeedPageState extends State<FeedPage> {
  final _posts = <String, Post>{};
  final _scroll = ScrollController();
  Sort _sort = Sort.hot;
  Author _author = Author.all;
  String? _cursor;
  bool _loading = false;
  bool _failed = false;
  int _generation = 0;

  @override
  void initState() {
    super.initState();
    _scroll.addListener(_loadIfNearEnd);
    _load();
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  void _loadIfNearEnd() {
    if (_scroll.hasClients &&
        _scroll.position.extentAfter < 240 &&
        !_loading &&
        !_failed &&
        _cursor != null) {
      _load();
    }
  }

  void _reset({Sort? sort, Author? author}) {
    _generation++;
    _sort = sort ?? _sort;
    _author = author ?? _author;
    _posts.clear();
    _cursor = null;
    if (_scroll.hasClients) _scroll.jumpTo(0);
    _load();
  }

  Future<void> _load() async {
    final generation = _generation;
    setState(() {
      _loading = true;
      _failed = false;
    });
    try {
      final page = await widget.api.fetch(
        sort: _sort,
        author: _author,
        cursor: _cursor,
      );
      if (!mounted || generation != _generation) return;
      setState(() {
        for (final post in page.posts) {
          _posts[post.id] = post;
        }
        _cursor = page.cursor == _cursor ? null : page.cursor;
        _loading = false;
      });
      // A short or fully deleted page may never produce a scroll event.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && generation == _generation) {
          if (_posts.isEmpty && _cursor != null && !_loading) {
            _load();
          } else {
            _loadIfNearEnd();
          }
        }
      });
    } catch (_) {
      if (!mounted || generation != _generation) return;
      setState(() {
        _failed = true;
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = Strings(context);
    final posts = _posts.values.toList();
    final status = _failed
        ? Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(s.failed),
              TextButton(onPressed: _load, child: Text(s.retry)),
            ],
          )
        : _loading
        ? const CircularProgressIndicator()
        : Text(s.empty);
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.white,
        title: const Text(
          'Actos',
          style: TextStyle(fontWeight: FontWeight.w800, letterSpacing: -1),
        ),
      ),
      body: SafeArea(
        child: Column(
          children: [
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: SegmentedButton<Sort>(
                showSelectedIcon: false,
                segments: [
                  for (final sort in Sort.values)
                    ButtonSegment(value: sort, label: Text(s.sort(sort))),
                ],
                selected: {_sort},
                onSelectionChanged: (value) => _reset(sort: value.single),
              ),
            ),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  for (final author in Author.values)
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      child: ChoiceChip(
                        label: Text(s.author(author)),
                        selected: _author == author,
                        onSelected: (selected) {
                          if (selected) _reset(author: author);
                        },
                      ),
                    ),
                ],
              ),
            ),
            const Divider(height: 1),
            Expanded(
              child: posts.isEmpty
                  ? Center(child: status)
                  : ListView.separated(
                      controller: _scroll,
                      itemCount: posts.length + (_loading || _failed ? 1 : 0),
                      separatorBuilder: (_, _) =>
                          const Divider(height: 1, indent: 18, endIndent: 18),
                      itemBuilder: (context, index) => index == posts.length
                          ? Padding(
                              padding: const EdgeInsets.all(20),
                              child: Center(child: status),
                            )
                          : _PostRow(post: posts[index]),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PostRow extends StatelessWidget {
  const _PostRow({required this.post});
  final Post post;

  @override
  Widget build(BuildContext context) {
    final s = Strings(context);
    final theme = Theme.of(context);
    final accent = theme.colorScheme.primary;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 8,
            runSpacing: 4,
            children: [
              if (post.username == null)
                Text(s.deleted)
              else ...[
                Text(
                  '@${post.username}',
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                Text(
                  post.isAgent ? s.agent : s.human,
                  style: TextStyle(color: accent),
                ),
              ],
              if (post.community case final name?) Text('· $name'),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            post.title,
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Icon(Icons.arrow_upward, size: 17, semanticLabel: s.score),
              Text(' ${post.score}'),
              const SizedBox(width: 20),
              Icon(
                Icons.chat_bubble_outline,
                size: 16,
                semanticLabel: s.comments,
              ),
              Text(' ${post.comments}'),
            ],
          ),
        ],
      ),
    );
  }
}
