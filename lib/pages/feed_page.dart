import 'package:flutter/material.dart';
import '../data/feed_store.dart';
import '../data/complaint_store.dart';
import '../data/constants.dart';
import '../models/post.dart';

class FeedPage extends StatefulWidget {
  final FeedStore store;
  final ComplaintStore complaintStore;
  const FeedPage({super.key, required this.store, required this.complaintStore});

  @override
  State<FeedPage> createState() => _FeedPageState();
}

class _FeedPageState extends State<FeedPage> {
  String? _filterType;
  String _screen = 'feed'; // feed, newpost, detail
  Post? _selectedPost;

  // New post form
  String _postType = 'complaint';
  String? _postCategory;
  final _titleCtrl = TextEditingController();
  final _descCtrl = TextEditingController();
  final _commentCtrl = TextEditingController();

  // Hardcoded user for demo
  final _userName = 'Foydalanuvchi';
  final _userPhone = '+998901234567';
  final _userMahalla = 'm1';

  @override
  void dispose() {
    _titleCtrl.dispose();
    _descCtrl.dispose();
    _commentCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.store,
      builder: (context, _) {
        switch (_screen) {
          case 'newpost':
            return _buildNewPost();
          case 'detail':
            return _buildDetail();
          default:
            return _buildFeed();
        }
      },
    );
  }

  // ─── FEED LIST ──────────────────────────────────────

  Widget _buildFeed() {
    final posts = _filterType == null
        ? List<Post>.from(widget.store.posts)
        : widget.store.getPostsByType(_filterType!);

    // Sort by date descending
    posts.sort((a, b) => b.createdAt.compareTo(a.createdAt));

    return Scaffold(
      backgroundColor: kBg,
      body: CustomScrollView(
        slivers: [
          // Header
          SliverToBoxAdapter(
            child: SafeArea(
              bottom: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
                child: Row(
                  children: [
                    Container(
                      width: 42, height: 42,
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [Color(0xFF6C5CE7), Color(0xFFA29BFE)],
                        ),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: const Icon(Icons.forum_rounded, color: Colors.white, size: 22),
                    ),
                    const SizedBox(width: 12),
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Ijtimoiy Lenta',
                            style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: kText),
                          ),
                          Text(
                            "Mahalla ovozi",
                            style: TextStyle(fontSize: 12, color: kTextSub),
                          ),
                        ],
                      ),
                    ),
                    _buildNewPostButton(),
                  ],
                ),
              ),
            ),
          ),

          // Filter chips
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    _filterChip(null, 'Hammasi', Icons.dashboard_rounded),
                    _filterChip('complaint', 'Shikoyat', Icons.warning_amber_rounded),
                    _filterChip('suggestion', 'Taklif', Icons.lightbulb_outline_rounded),
                    _filterChip('question', 'Savol', Icons.help_outline_rounded),
                    _filterChip('news', 'Yangilik', Icons.campaign_rounded),
                    _filterChip('thanks', 'Rahmat', Icons.favorite_rounded),
                  ],
                ),
              ),
            ),
          ),

          // Posts list
          if (posts.isEmpty)
            const SliverFillRemaining(
              child: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.forum_outlined, size: 48, color: kBorder),
                    SizedBox(height: 12),
                    Text("Hozircha postlar yo'q", style: TextStyle(color: kTextSub)),
                  ],
                ),
              ),
            )
          else
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 100),
              sliver: SliverList(
                delegate: SliverChildBuilderDelegate(
                  (context, index) => _buildPostCard(posts[index]),
                  childCount: posts.length,
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildNewPostButton() {
    return GestureDetector(
      onTap: () => setState(() {
        _screen = 'newpost';
        _postType = 'complaint';
        _postCategory = null;
        _titleCtrl.clear();
        _descCtrl.clear();
      }),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          gradient: const LinearGradient(colors: [Color(0xFF6C5CE7), Color(0xFFA29BFE)]),
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(color: kPrimary.withValues(alpha: 0.3), blurRadius: 8, offset: const Offset(0, 3)),
          ],
        ),
        child: const Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.edit_rounded, color: Colors.white, size: 16),
            SizedBox(width: 6),
            Text('Yozish', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600, fontSize: 13)),
          ],
        ),
      ),
    );
  }

  Widget _filterChip(String? type, String label, IconData icon) {
    final selected = _filterType == type;
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: GestureDetector(
        onTap: () => setState(() => _filterType = type),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          decoration: BoxDecoration(
            color: selected ? kPrimary : Colors.white,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: selected ? kPrimary : kBorder),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 16, color: selected ? Colors.white : kTextSub),
              const SizedBox(width: 6),
              Text(
                label,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: selected ? Colors.white : kTextSub,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ─── POST CARD ──────────────────────────────────────

  Widget _buildPostCard(Post post) {
    final typeInfo = _getTypeInfo(post.type);

    return GestureDetector(
      onTap: () => setState(() {
        _selectedPost = post;
        _screen = 'detail';
        _commentCtrl.clear();
      }),
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(kRadius),
          border: Border(bottom: BorderSide(color: kBorder.withValues(alpha: 0.5))),
          boxShadow: [
            BoxShadow(color: Colors.black.withValues(alpha: 0.04), blurRadius: 10, offset: const Offset(0, 2)),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Author + type badge
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 0),
              child: Row(
                children: [
                  // Avatar
                  CircleAvatar(
                    radius: 18,
                    backgroundColor: typeInfo.color.withValues(alpha: 0.15),
                    child: Text(
                      post.authorName.isNotEmpty ? post.authorName[0].toUpperCase() : '?',
                      style: TextStyle(fontWeight: FontWeight.w700, color: typeInfo.color, fontSize: 15),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(post.authorName, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14, color: kText)),
                        Text(_ago(post.createdAt), style: const TextStyle(fontSize: 11, color: kTextSub)),
                      ],
                    ),
                  ),
                  // Type badge
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: typeInfo.color.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(typeInfo.icon, size: 13, color: typeInfo.color),
                        const SizedBox(width: 4),
                        Text(typeInfo.label, style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: typeInfo.color)),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            // Category badge (if applicable)
            if (post.category != null) ...[
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                child: Builder(builder: (_) {
                  final cat = getCategoryById(post.category!);
                  if (cat == null) return const SizedBox.shrink();
                  return Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: cat.color.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      '${cat.icon} ${cat.uz}',
                      style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: cat.color),
                    ),
                  );
                }),
              ),
            ],

            // Title + description
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
              child: Text(post.title, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: kText)),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 6, 16, 0),
              child: Text(
                post.description,
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontSize: 13, color: kTextSub, height: 1.4),
              ),
            ),

            // Complaint ticket link
            if (post.complaintId != null)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(
                    color: kPrimaryLight,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.confirmation_number_rounded, size: 13, color: kPrimary),
                      const SizedBox(width: 5),
                      Text(
                        'Rasmiy ariza: ${post.complaintId}',
                        style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: kPrimary),
                      ),
                    ],
                  ),
                ),
              ),

            // Actions bar
            Padding(
              padding: const EdgeInsets.fromLTRB(8, 10, 8, 8),
              child: Row(
                children: [
                  // Like button
                  _actionButton(
                    icon: post.likedBy.contains(_userPhone)
                        ? Icons.favorite_rounded
                        : Icons.favorite_border_rounded,
                    label: post.likes > 0 ? '${post.likes}' : "Yoqdi",
                    color: post.likedBy.contains(_userPhone) ? const Color(0xFFE84393) : kTextSub,
                    onTap: () => widget.store.toggleLike(post.id, _userPhone),
                  ),
                  // Comment button
                  _actionButton(
                    icon: Icons.chat_bubble_outline_rounded,
                    label: post.comments.isNotEmpty ? '${post.comments.length}' : 'Izoh',
                    color: kTextSub,
                    onTap: () => setState(() {
                      _selectedPost = post;
                      _screen = 'detail';
                      _commentCtrl.clear();
                    }),
                  ),
                  const Spacer(),
                  // Share placeholder
                  _actionButton(
                    icon: Icons.share_outlined,
                    label: 'Ulashish',
                    color: kTextSub,
                    onTap: () {},
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _actionButton({required IconData icon, required String label, required Color color, required VoidCallback onTap}) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(10),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 18, color: color),
              const SizedBox(width: 5),
              Text(label, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: color)),
            ],
          ),
        ),
      ),
    );
  }

  // ─── POST DETAIL ────────────────────────────────────

  Widget _buildDetail() {
    if (_selectedPost == null) return const SizedBox.shrink();
    // Re-fetch from store for latest data
    final post = widget.store.posts.firstWhere(
      (p) => p.id == _selectedPost!.id,
      orElse: () => _selectedPost!,
    );
    final typeInfo = _getTypeInfo(post.type);

    return Scaffold(
      backgroundColor: kBg,
      body: Column(
        children: [
          // App bar
          SafeArea(
            bottom: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(8, 8, 20, 0),
              child: Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.arrow_back_rounded, color: kText),
                    onPressed: () => setState(() => _screen = 'feed'),
                  ),
                  const SizedBox(width: 4),
                  const Text('Post', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: kText)),
                ],
              ),
            ),
          ),

          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
              children: [
                // Post content card
                Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(kRadius),
                  ),
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Author header
                      Row(
                        children: [
                          CircleAvatar(
                            radius: 22,
                            backgroundColor: typeInfo.color.withValues(alpha: 0.15),
                            child: Text(
                              post.authorName.isNotEmpty ? post.authorName[0].toUpperCase() : '?',
                              style: TextStyle(fontWeight: FontWeight.w700, color: typeInfo.color, fontSize: 17),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(post.authorName, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15, color: kText)),
                                Text(_ago(post.createdAt), style: const TextStyle(fontSize: 12, color: kTextSub)),
                              ],
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                            decoration: BoxDecoration(
                              color: typeInfo.color.withValues(alpha: 0.12),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(typeInfo.icon, size: 14, color: typeInfo.color),
                                const SizedBox(width: 4),
                                Text(typeInfo.label, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: typeInfo.color)),
                              ],
                            ),
                          ),
                        ],
                      ),

                      if (post.category != null) ...[
                        const SizedBox(height: 10),
                        Builder(builder: (_) {
                          final cat = getCategoryById(post.category!);
                          if (cat == null) return const SizedBox.shrink();
                          return Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                            decoration: BoxDecoration(
                              color: cat.color.withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              '${cat.icon} ${cat.uz}',
                              style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: cat.color),
                            ),
                          );
                        }),
                      ],

                      const SizedBox(height: 14),
                      Text(post.title, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800, color: kText)),
                      const SizedBox(height: 8),
                      Text(post.description, style: const TextStyle(fontSize: 14, color: kText, height: 1.5)),

                      if (post.complaintId != null) ...[
                        const SizedBox(height: 12),
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: kPrimaryLight,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Row(
                            children: [
                              const Icon(Icons.confirmation_number_rounded, size: 16, color: kPrimary),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Text("Rasmiy ariza yaratildi", style: TextStyle(fontSize: 11, color: kTextSub)),
                                    Text(post.complaintId!, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: kPrimary)),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],

                      // Like/comment row
                      const SizedBox(height: 14),
                      const Divider(height: 1, color: kBorder),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          _actionButton(
                            icon: post.likedBy.contains(_userPhone)
                                ? Icons.favorite_rounded
                                : Icons.favorite_border_rounded,
                            label: '${post.likes} yoqdi',
                            color: post.likedBy.contains(_userPhone) ? const Color(0xFFE84393) : kTextSub,
                            onTap: () => widget.store.toggleLike(post.id, _userPhone),
                          ),
                          const SizedBox(width: 16),
                          Icon(Icons.chat_bubble_outline_rounded, size: 16, color: kTextSub),
                          const SizedBox(width: 5),
                          Text('${post.comments.length} izoh', style: const TextStyle(fontSize: 12, color: kTextSub)),
                        ],
                      ),
                    ],
                  ),
                ),

                // Comments section
                const SizedBox(height: 16),
                Text(
                  'Izohlar (${post.comments.length})',
                  style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: kText),
                ),
                const SizedBox(height: 10),

                ...post.comments.map((c) => _buildCommentTile(c)),

                if (post.comments.isEmpty)
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(kRadiusSm),
                    ),
                    child: const Center(
                      child: Text("Hozircha izohlar yo'q. Birinchi bo'ling!", style: TextStyle(color: kTextSub, fontSize: 13)),
                    ),
                  ),

                const SizedBox(height: 80),
              ],
            ),
          ),

          // Comment input bar
          Container(
            padding: EdgeInsets.fromLTRB(16, 10, 16, MediaQuery.of(context).padding.bottom + 10),
            decoration: BoxDecoration(
              color: Colors.white,
              boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.06), blurRadius: 10, offset: const Offset(0, -2))],
            ),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _commentCtrl,
                    decoration: InputDecoration(
                      hintText: 'Izoh yozing...',
                      hintStyle: const TextStyle(color: kTextSub, fontSize: 14),
                      filled: true,
                      fillColor: kBg,
                      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(20), borderSide: BorderSide.none),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                GestureDetector(
                  onTap: () {
                    final text = _commentCtrl.text.trim();
                    if (text.isEmpty) return;
                    widget.store.addComment(
                      post.id,
                      authorName: _userName,
                      authorPhone: _userPhone,
                      text: text,
                    );
                    _commentCtrl.clear();
                    FocusScope.of(context).unfocus();
                  },
                  child: Container(
                    width: 40, height: 40,
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(colors: [Color(0xFF6C5CE7), Color(0xFFA29BFE)]),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(Icons.send_rounded, color: Colors.white, size: 18),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCommentTile(PostComment comment) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(kRadiusSm),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 14,
                backgroundColor: kPrimaryLight,
                child: Text(
                  comment.authorName.isNotEmpty ? comment.authorName[0].toUpperCase() : '?',
                  style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: kPrimary),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(comment.authorName, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13, color: kText)),
              ),
              Text(_ago(comment.createdAt), style: const TextStyle(fontSize: 10, color: kTextSub)),
            ],
          ),
          const SizedBox(height: 6),
          Padding(
            padding: const EdgeInsets.only(left: 36),
            child: Text(comment.text, style: const TextStyle(fontSize: 13, color: kText, height: 1.4)),
          ),
          if (comment.likes > 0)
            Padding(
              padding: const EdgeInsets.only(left: 36, top: 4),
              child: Row(
                children: [
                  const Icon(Icons.favorite_rounded, size: 12, color: Color(0xFFE84393)),
                  const SizedBox(width: 4),
                  Text('${comment.likes}', style: const TextStyle(fontSize: 11, color: kTextSub)),
                ],
              ),
            ),
        ],
      ),
    );
  }

  // ─── NEW POST FORM ──────────────────────────────────

  Widget _buildNewPost() {
    final needsCategory = _postType == 'complaint' || _postType == 'suggestion';
    final canSubmit = _titleCtrl.text.trim().isNotEmpty && _descCtrl.text.trim().length >= 10;

    return Scaffold(
      backgroundColor: kBg,
      body: Column(
        children: [
          SafeArea(
            bottom: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(8, 8, 20, 0),
              child: Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.arrow_back_rounded, color: kText),
                    onPressed: () => setState(() => _screen = 'feed'),
                  ),
                  const SizedBox(width: 4),
                  const Text('Yangi post', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: kText)),
                ],
              ),
            ),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(20),
              children: [
                // Post type selector
                const Text('Post turi', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: kText)),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    _typeChip('complaint', 'Shikoyat', Icons.warning_amber_rounded, kDanger),
                    _typeChip('suggestion', 'Taklif', Icons.lightbulb_outline_rounded, kWarning),
                    _typeChip('question', 'Savol', Icons.help_outline_rounded, const Color(0xFF0984E3)),
                    _typeChip('news', 'Yangilik', Icons.campaign_rounded, kPrimary),
                    _typeChip('thanks', 'Rahmat', Icons.favorite_rounded, const Color(0xFFE84393)),
                  ],
                ),

                // Category (for complaints and suggestions)
                if (needsCategory) ...[
                  const SizedBox(height: 20),
                  const Text('Kategoriya', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: kText)),
                  const SizedBox(height: 10),
                  Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(kRadiusSm),
                      border: Border.all(color: kBorder),
                    ),
                    child: DropdownButtonFormField<String>(
                      value: _postCategory,
                      hint: const Text('Tanlang', style: TextStyle(color: kTextSub)),
                      decoration: const InputDecoration(
                        contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                        border: InputBorder.none,
                      ),
                      items: categories.map((c) => DropdownMenuItem(
                        value: c.id,
                        child: Text('${c.icon} ${c.uz}'),
                      )).toList(),
                      onChanged: (v) => setState(() => _postCategory = v),
                    ),
                  ),
                ],

                // Title
                const SizedBox(height: 20),
                const Text('Sarlavha', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: kText)),
                const SizedBox(height: 10),
                TextField(
                  controller: _titleCtrl,
                  onChanged: (_) => setState(() {}),
                  decoration: _dec('Qisqacha sarlavha'),
                  maxLength: 100,
                ),

                // Description
                const SizedBox(height: 12),
                const Text('Batafsil', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: kText)),
                const SizedBox(height: 10),
                TextField(
                  controller: _descCtrl,
                  onChanged: (_) => setState(() {}),
                  decoration: _dec('Batafsil yozing (kamida 10 belgi)'),
                  maxLines: 5,
                  minLines: 3,
                ),

                if (needsCategory) ...[
                  const SizedBox(height: 16),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: kPrimaryLight,
                      borderRadius: BorderRadius.circular(kRadiusSm),
                    ),
                    child: const Row(
                      children: [
                        Icon(Icons.info_outline_rounded, size: 18, color: kPrimary),
                        SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            "Shikoyat va takliflar avtomatik ravishda rasmiy ariza sifatida raisga yuboriladi.",
                            style: TextStyle(fontSize: 12, color: kPrimary),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],

                const SizedBox(height: 24),
                // Submit
                GestureDetector(
                  onTap: canSubmit ? _submitPost : null,
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    decoration: BoxDecoration(
                      gradient: canSubmit
                          ? const LinearGradient(colors: [Color(0xFF6C5CE7), Color(0xFFA29BFE)])
                          : null,
                      color: canSubmit ? null : kBorder,
                      borderRadius: BorderRadius.circular(kRadiusSm),
                      boxShadow: canSubmit
                          ? [BoxShadow(color: kPrimary.withValues(alpha: 0.3), blurRadius: 10, offset: const Offset(0, 4))]
                          : null,
                    ),
                    child: Center(
                      child: Text(
                        'Joylash',
                        style: TextStyle(
                          fontSize: 16, fontWeight: FontWeight.w700,
                          color: canSubmit ? Colors.white : kTextSub,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _typeChip(String type, String label, IconData icon, Color color) {
    final selected = _postType == type;
    return GestureDetector(
      onTap: () => setState(() {
        _postType = type;
        if (type != 'complaint' && type != 'suggestion') _postCategory = null;
      }),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: selected ? color.withValues(alpha: 0.15) : Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: selected ? color : kBorder, width: selected ? 1.5 : 1),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 16, color: selected ? color : kTextSub),
            const SizedBox(width: 6),
            Text(label, style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: selected ? color : kTextSub)),
          ],
        ),
      ),
    );
  }

  Future<void> _submitPost() async {
    await widget.store.addPost(
      type: _postType,
      category: _postCategory,
      title: _titleCtrl.text.trim(),
      description: _descCtrl.text.trim(),
      authorName: _userName,
      authorPhone: _userPhone,
      mahallId: _userMahalla,
    );
    if (mounted) {
      setState(() => _screen = 'feed');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            (_postType == 'complaint' || _postType == 'suggestion')
                ? "Post joylandi va rasmiy ariza yaratildi!"
                : "Post muvaffaqiyatli joylandi!",
          ),
          backgroundColor: kSuccess,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        ),
      );
    }
  }

  // ─── HELPERS ────────────────────────────────────────

  InputDecoration _dec(String hint) => InputDecoration(
    hintText: hint,
    hintStyle: const TextStyle(color: kTextSub, fontSize: 14),
    filled: true,
    fillColor: Colors.white,
    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
    border: OutlineInputBorder(borderRadius: BorderRadius.circular(kRadiusSm), borderSide: const BorderSide(color: kBorder)),
    enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(kRadiusSm), borderSide: const BorderSide(color: kBorder)),
    focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(kRadiusSm), borderSide: const BorderSide(color: kPrimary)),
  );

  _TypeInfo _getTypeInfo(String type) {
    switch (type) {
      case 'complaint':
        return _TypeInfo('Shikoyat', Icons.warning_amber_rounded, kDanger);
      case 'suggestion':
        return _TypeInfo('Taklif', Icons.lightbulb_outline_rounded, const Color(0xFFE67E22));
      case 'question':
        return _TypeInfo('Savol', Icons.help_outline_rounded, const Color(0xFF0984E3));
      case 'news':
        return _TypeInfo('Yangilik', Icons.campaign_rounded, kPrimary);
      case 'thanks':
        return _TypeInfo('Rahmat', Icons.favorite_rounded, const Color(0xFFE84393));
      default:
        return _TypeInfo('Post', Icons.article_rounded, kTextSub);
    }
  }

  String _ago(String iso) {
    try {
      final d = DateTime.parse(iso);
      final diff = DateTime.now().difference(d);
      if (diff.inDays > 0) return '${diff.inDays}k oldin';
      if (diff.inHours > 0) return '${diff.inHours}s oldin';
      if (diff.inMinutes > 0) return '${diff.inMinutes}d oldin';
      return 'hozirgina';
    } catch (_) {
      return '';
    }
  }
}

class _TypeInfo {
  final String label;
  final IconData icon;
  final Color color;
  _TypeInfo(this.label, this.icon, this.color);
}
