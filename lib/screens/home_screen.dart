import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:smart_library_app/models/book_model.dart';
import 'package:smart_library_app/services/book_service.dart';
import 'package:smart_library_app/screens/book_detail_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final BookService _bookService = BookService();
  bool _isLibraryMode = false;
  Future<List<BookModel>>? _exploreFuture;
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadInitialData();
  }

  void _loadInitialData() {
    setState(() {
      _exploreFuture = _bookService.fetchFromOpenLibrary('Flutter');
    });
  }

  void _onSearch(String query) {
    if (query.isEmpty) return;
    setState(() {
      _isLibraryMode = false;
      _exploreFuture = _bookService.fetchFromOpenLibrary(query);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'TH3 - Trần Thị Thùy Dương - 2351160513',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        backgroundColor: Colors.deepPurple,
        foregroundColor: Colors.white,
        // Phần Search dưới AppBar theo chuẩn Material Design 3
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(70),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
            child: SearchBar(
              controller: _searchController,
              hintText: 'Tìm kiếm sách...',
              leading: const Icon(Icons.search),
              trailing: [
                if (_searchController.text.isNotEmpty)
                  IconButton(
                    icon: const Icon(Icons.clear),
                    onPressed: () {
                      _searchController.clear();
                      _loadInitialData();
                    },
                  ),
              ],
              onSubmitted: _onSearch,
              elevation: WidgetStateProperty.all(0),
              backgroundColor: WidgetStateProperty.all(Colors.white.withOpacity(0.9)),
              shape: WidgetStateProperty.all(
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
              ),
            ),
          ),
        ),
      ),
      body: _isLibraryMode ? _buildLibraryView() : _buildExploreView(),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _isLibraryMode ? 1 : 0,
        selectedItemColor: Colors.deepPurple,
        onTap: (index) {
          setState(() => _isLibraryMode = index == 1);
        },
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.explore), label: 'Khám phá'),
          BottomNavigationBarItem(icon: Icon(Icons.library_books), label: 'Thư viện'),
        ],
      ),
    );
  }

  Widget _buildExploreView() {
    return FutureBuilder<List<BookModel>>(
      future: _exploreFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        if (snapshot.hasError) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.error_outline, size: 60, color: Colors.red),
                const SizedBox(height: 12),
                const Text('Lỗi tải dữ liệu hoặc mất mạng!'),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: _loadInitialData,
                  child: const Text('Thử lại (Retry)'),
                ),
              ],
            ),
          );
        }

        if (snapshot.hasData) {
          final books = snapshot.data!;
          if (books.isEmpty) {
            return const Center(child: Text('Không tìm thấy kết quả nào.'));
          }
          return GridView.builder(
            padding: const EdgeInsets.all(12),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2, crossAxisSpacing: 10, mainAxisSpacing: 10, childAspectRatio: 0.7,
            ),
            itemCount: books.length,
            itemBuilder: (context, index) => _buildBookCard(context, books[index], isExplore: true),
          );
        }
        return const SizedBox();
      },
    );
  }

  Widget _buildLibraryView() {
    return StreamBuilder<List<BookModel>>(
      stream: _bookService.getLibraryStream(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        if (!snapshot.hasData || snapshot.data!.isEmpty) {
          return const Center(child: Text('Thư viện của bạn đang trống.'));
        }
        final books = snapshot.data!;
        return GridView.builder(
          padding: const EdgeInsets.all(12),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2, crossAxisSpacing: 10, mainAxisSpacing: 10, childAspectRatio: 0.7,
          ),
          itemCount: books.length,
          itemBuilder: (context, index) => _buildBookCard(context, books[index], isExplore: false),
        );
      },
    );
  }

  Widget _buildBookCard(BuildContext context, BookModel book, {required bool isExplore}) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => BookDetailScreen(book: book, isFromLibrary: !isExplore),
          ),
        );
      },
      child: Card(
        elevation: 4,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Hero(
                tag: book.id,
                child: ClipRRect(
                  borderRadius: const BorderRadius.vertical(top: Radius.circular(10)),
                  child: CachedNetworkImage(
                    imageUrl: book.imageUrl,
                    width: double.infinity,
                    fit: BoxFit.cover,
                    placeholder: (context, url) => const Center(child: CircularProgressIndicator(strokeWidth: 2)),
                    errorWidget: (context, url, error) => const Icon(Icons.book, size: 50),
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(book.title, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.bold)),
                  Text(book.author, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: Colors.grey, fontSize: 12)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
