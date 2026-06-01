import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

void main() {
  runApp(const MyApp());
}

const _accentColor = Color(0xFF2B637B);
const _textColor = Color(0xFF04021D);
const _mutedTextColor = Color(0xFF686777);
const _reqresApiKey = String.fromEnvironment('REQRES_API_KEY');

class MyApp extends StatelessWidget {
  const MyApp({super.key, UserRepository? repository})
    : repository = repository ?? const ReqresUserRepository();

  final UserRepository repository;

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        Provider<UserRepository>.value(value: repository),
        ChangeNotifierProvider(create: (_) => AppState()),
      ],
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'Palindrome User Picker',
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(seedColor: _accentColor),
          fontFamily: 'Poppins',
          scaffoldBackgroundColor: Colors.white,
          useMaterial3: true,
        ),
        home: const FirstScreen(),
      ),
    );
  }
}

class AppState extends ChangeNotifier {
  String _name = '';
  String? _selectedUserName;

  String get name => _name;
  String get selectedUserName => _selectedUserName ?? 'Selected User Name';

  void setName(String value) {
    _name = value.trim();
    notifyListeners();
  }

  void selectUser(User user) {
    _selectedUserName = user.fullName;
    notifyListeners();
  }
}

class User {
  const User({
    required this.id,
    required this.email,
    required this.firstName,
    required this.lastName,
    required this.avatar,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'] as int,
      email: json['email'] as String,
      firstName: json['first_name'] as String,
      lastName: json['last_name'] as String,
      avatar: json['avatar'] as String,
    );
  }

  final int id;
  final String email;
  final String firstName;
  final String lastName;
  final String avatar;

  String get fullName => '$firstName $lastName';
}

class UsersPage {
  const UsersPage({
    required this.users,
    required this.page,
    required this.totalPages,
  });

  final List<User> users;
  final int page;
  final int totalPages;
}

abstract class UserRepository {
  Future<UsersPage> fetchUsers({required int page, required int perPage});
}

class ReqresUserRepository implements UserRepository {
  const ReqresUserRepository({this.apiKey = _reqresApiKey, this.perPage = 10});

  final String apiKey;
  final int perPage;

  @override
  Future<UsersPage> fetchUsers({
    required int page,
    required int perPage,
  }) async {
    if (apiKey.isEmpty) {
      throw const ReqresApiKeyMissingException();
    }

    final uri = Uri.https('reqres.in', '/api/users', {
      'page': '$page',
      'per_page': '$perPage',
    });
    final client = HttpClient();
    try {
      final request = await client.getUrl(uri);
      request.headers.set('x-api-key', apiKey);
      final response = await request.close();
      final body = await response.transform(utf8.decoder).join();

      if (response.statusCode != HttpStatus.ok) {
        throw HttpException('Reqres returned ${response.statusCode}');
      }

      final payload = jsonDecode(body) as Map<String, dynamic>;
      final data = payload['data'] as List<dynamic>;
      return UsersPage(
        users: data
            .map((item) => User.fromJson(item as Map<String, dynamic>))
            .toList(),
        page: payload['page'] as int,
        totalPages: payload['total_pages'] as int,
      );
    } finally {
      client.close(force: true);
    }
  }
}

class ReqresApiKeyMissingException implements Exception {
  const ReqresApiKeyMissingException();
}

class FirstScreen extends StatefulWidget {
  const FirstScreen({super.key});

  @override
  State<FirstScreen> createState() => _FirstScreenState();
}

class _FirstScreenState extends State<FirstScreen> {
  final _nameController = TextEditingController();
  final _palindromeController = TextEditingController();

  @override
  void dispose() {
    _nameController.dispose();
    _palindromeController.dispose();
    super.dispose();
  }

  bool _isPalindrome(String value) {
    final normalized = value.toLowerCase().replaceAll(RegExp(r'[^a-z0-9]'), '');
    return normalized.isNotEmpty &&
        normalized == normalized.split('').reversed.join();
  }

  void _showPalindromeResult() {
    final isPalindrome = _isPalindrome(_palindromeController.text);
    showDialog<void>(
      context: context,
      builder: (context) {
        return AlertDialog(
          content: Text(isPalindrome ? 'isPalindrome' : 'not palindrome'),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('OK'),
            ),
          ],
        );
      },
    );
  }

  void _goToSecondScreen() {
    context.read<AppState>().setName(_nameController.text);
    Navigator.of(
      context,
    ).push(MaterialPageRoute<void>(builder: (_) => const SecondScreen()));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          Image.asset(
            'assets/images/first_screen_background.png',
            fit: BoxFit.cover,
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 41),
              child: Column(
                children: [
                  const Spacer(flex: 3),
                  Container(
                    width: 116,
                    height: 116,
                    decoration: const BoxDecoration(
                      shape: BoxShape.circle,
                      color: Color(0x669ED6DF),
                    ),
                    child: Image.asset(
                      'assets/images/ic_photo.png',
                      width: 32,
                      height: 32,
                    ),
                  ),
                  const Spacer(flex: 2),
                  _RoundedInput(controller: _nameController, hintText: 'Name'),
                  const SizedBox(height: 17),
                  _RoundedInput(
                    controller: _palindromeController,
                    hintText: 'Palindrome',
                  ),
                  const SizedBox(height: 39),
                  PrimaryButton(
                    label: 'CHECK',
                    onPressed: _showPalindromeResult,
                  ),
                  const SizedBox(height: 13),
                  PrimaryButton(label: 'NEXT', onPressed: _goToSecondScreen),
                  const Spacer(flex: 4),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class SecondScreen extends StatelessWidget {
  const SecondScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const SuitmediaAppBar(title: 'Second Screen'),
      body: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 21, 20, 28),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Welcome',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w400,
                  color: _textColor,
                ),
              ),
              Consumer<AppState>(
                builder: (context, state, _) {
                  return Text(
                    state.name.isEmpty ? '-' : state.name,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                      color: _textColor,
                    ),
                  );
                },
              ),
              const Spacer(),
              Center(
                child: Consumer<AppState>(
                  builder: (context, state, _) {
                    return Text(
                      state.selectedUserName,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.w600,
                        color: _textColor,
                      ),
                    );
                  },
                ),
              ),
              const Spacer(),
              PrimaryButton(
                label: 'Choose a User',
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => const ThirdScreen(),
                    ),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class ThirdScreen extends StatefulWidget {
  const ThirdScreen({super.key});

  @override
  State<ThirdScreen> createState() => _ThirdScreenState();
}

class _ThirdScreenState extends State<ThirdScreen> {
  static const _perPage = 10;

  final _scrollController = ScrollController();
  final List<User> _users = [];
  int _page = 0;
  int _totalPages = 1;
  bool _isInitialLoading = true;
  bool _isLoadingMore = false;
  String? _errorMessage;

  bool get _hasNextPage => _page < _totalPages;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_loadMoreWhenNeeded);
    _refreshUsers();
  }

  @override
  void dispose() {
    _scrollController
      ..removeListener(_loadMoreWhenNeeded)
      ..dispose();
    super.dispose();
  }

  void _loadMoreWhenNeeded() {
    if (!_scrollController.hasClients ||
        _isLoadingMore ||
        _isInitialLoading ||
        !_hasNextPage) {
      return;
    }
    final position = _scrollController.position;
    if (position.pixels >= position.maxScrollExtent - 120) {
      _loadNextPage();
    }
  }

  Future<void> _refreshUsers() async {
    setState(() {
      _isInitialLoading = true;
      _errorMessage = null;
      _page = 0;
      _totalPages = 1;
      _users.clear();
    });

    try {
      final page = await context.read<UserRepository>().fetchUsers(
        page: 1,
        perPage: _perPage,
      );
      if (!mounted) return;
      setState(() {
        _users.addAll(page.users);
        _page = page.page;
        _totalPages = page.totalPages;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _errorMessage = _userLoadErrorMessage(error);
      });
    } finally {
      if (mounted) {
        setState(() {
          _isInitialLoading = false;
        });
      }
    }
  }

  Future<void> _loadNextPage() async {
    if (!_hasNextPage) return;
    setState(() {
      _isLoadingMore = true;
      _errorMessage = null;
    });

    try {
      final nextPage = await context.read<UserRepository>().fetchUsers(
        page: _page + 1,
        perPage: _perPage,
      );
      if (!mounted) return;
      setState(() {
        _users.addAll(nextPage.users);
        _page = nextPage.page;
        _totalPages = nextPage.totalPages;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _errorMessage = _userLoadErrorMessage(error);
      });
    } finally {
      if (mounted) {
        setState(() {
          _isLoadingMore = false;
        });
      }
    }
  }

  void _selectUser(User user) {
    context.read<AppState>().selectUser(user);
    Navigator.of(context).pop();
  }

  String _userLoadErrorMessage(Object error) {
    if (error is ReqresApiKeyMissingException) {
      return 'Missing Reqres API key';
    }
    if (error is SocketException) {
      return 'No internet connection';
    }
    return 'Unable to load users';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const SuitmediaAppBar(title: 'Third Screen'),
      body: SafeArea(
        top: false,
        child: RefreshIndicator(
          color: _accentColor,
          onRefresh: _refreshUsers,
          child: _buildBody(),
        ),
      ),
    );
  }

  Widget _buildBody() {
    if (_isInitialLoading) {
      return const Center(
        child: CircularProgressIndicator(color: _accentColor),
      );
    }

    if (_users.isEmpty) {
      return ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        children: [
          SizedBox(height: MediaQuery.sizeOf(context).height * 0.32),
          Center(
            child: Text(
              _errorMessage ?? 'No users found',
              style: const TextStyle(fontSize: 16, color: _mutedTextColor),
            ),
          ),
        ],
      );
    }

    return ListView.separated(
      controller: _scrollController,
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 28),
      itemBuilder: (context, index) {
        if (index == _users.length) {
          return const Padding(
            padding: EdgeInsets.symmetric(vertical: 16),
            child: Center(
              child: CircularProgressIndicator(color: _accentColor),
            ),
          );
        }
        return UserListTile(
          user: _users[index],
          onTap: () => _selectUser(_users[index]),
        );
      },
      separatorBuilder: (context, index) {
        return const Divider(
          height: 1,
          thickness: 0.5,
          color: Color(0xFFE2E3E4),
        );
      },
      itemCount: _users.length + (_isLoadingMore ? 1 : 0),
    );
  }
}

class UserListTile extends StatelessWidget {
  const UserListTile({super.key, required this.user, required this.onTap});

  final User user;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: SizedBox(
        height: 80,
        child: Row(
          children: [
            ClipOval(
              child: Image.network(
                user.avatar,
                width: 49,
                height: 49,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) {
                  return Image.asset(
                    'assets/images/profile_placeholder.png',
                    width: 49,
                    height: 49,
                    fit: BoxFit.cover,
                  );
                },
              ),
            ),
            const SizedBox(width: 20),
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    user.fullName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: _textColor,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    user.email.toUpperCase(),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w500,
                      color: _mutedTextColor,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class SuitmediaAppBar extends StatelessWidget implements PreferredSizeWidget {
  const SuitmediaAppBar({super.key, required this.title});

  final String title;

  @override
  Size get preferredSize => const Size.fromHeight(64);

  @override
  Widget build(BuildContext context) {
    return AppBar(
      backgroundColor: Colors.white,
      foregroundColor: _textColor,
      elevation: 0,
      surfaceTintColor: Colors.white,
      centerTitle: true,
      leading: IconButton(
        icon: const Icon(
          Icons.arrow_back_ios_new,
          color: Color(0xFF554AF0),
          size: 20,
        ),
        onPressed: () => Navigator.of(context).maybePop(),
      ),
      title: Text(
        title,
        style: const TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.w600,
          color: _textColor,
        ),
      ),
      bottom: const PreferredSize(
        preferredSize: Size.fromHeight(1),
        child: Divider(height: 1, thickness: 0.5, color: Color(0xFFE2E3E4)),
      ),
    );
  }
}

class PrimaryButton extends StatelessWidget {
  const PrimaryButton({
    super.key,
    required this.label,
    required this.onPressed,
  });

  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 41,
      child: FilledButton(
        style: FilledButton.styleFrom(
          backgroundColor: _accentColor,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          textStyle: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
        ),
        onPressed: onPressed,
        child: Text(label),
      ),
    );
  }
}

class _RoundedInput extends StatelessWidget {
  const _RoundedInput({required this.controller, required this.hintText});

  final TextEditingController controller;
  final String hintText;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 41,
      child: TextField(
        controller: controller,
        decoration: InputDecoration(
          filled: true,
          fillColor: Colors.white,
          hintText: hintText,
          hintStyle: const TextStyle(
            color: Color(0xFFC4C4C4),
            fontSize: 16,
            fontWeight: FontWeight.w500,
          ),
          contentPadding: const EdgeInsets.symmetric(horizontal: 18),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide.none,
          ),
        ),
      ),
    );
  }
}
