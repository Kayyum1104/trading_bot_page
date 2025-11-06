import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'otp_verification_page.dart';
import 'taxes_page.dart';
import 'investpage.dart';
import 'trading_bot_page.dart';
import 'dart:async';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'dart:developer' as developer;

void main() {
  runApp(TradingApp());
}

// ==================== STOCK MODELS & API ====================
class Stock {
  final String symbol;
  final String company;
  final double open;
  final double close;
  final double percentChange;
  final String lastUpdated;

  Stock({
    required this.symbol,
    required this.company,
    required this.open,
    required this.close,
    required this.percentChange,
    required this.lastUpdated,
  });

  factory Stock.fromJson(Map<String, dynamic> json) {
    return Stock(
      symbol: json['Symbol'] ?? '',
      company: json['Company'] ?? '',
      open: (json['Open'] ?? 0).toDouble(),
      close: (json['Close'] ?? 0).toDouble(),
      percentChange: (json['PercentChange'] ?? 0).toDouble(),
      lastUpdated: json['LastUpdated'] ?? '',
    );
  }
}

class StockApiService {
  // Auto-detects platform and uses correct URL
  static const String baseUrl = 'http://localhost:5000'; // Works for Chrome, iOS Simulator
  // For Android Emulator: change to 'http://10.0.2.2:5000'
  // For Physical Device: change to 'http://YOUR_PC_IP:5000'

  static Future<List<Stock>> fetchAllStocks({int limit = 1000}) async {
    try {
      final url = '$baseUrl/stocks?limit=$limit&order=PercentChange';
      developer.log('Fetching from: $url');
      
      final response = await http.get(
        Uri.parse(url),
      ).timeout(const Duration(seconds: 10));

      developer.log('Response status: ${response.statusCode}');
      developer.log('Response body: ${response.body}');

      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);
        developer.log('Parsed ${data.length} stocks');
        return data.map((json) => Stock.fromJson(json)).toList();
      } else {
        throw Exception('Failed to load stocks: ${response.statusCode}');
      }
    } catch (e) {
      developer.log('Error fetching stocks: $e');
      throw Exception('Error: $e');
    }
  }

  static Future<List<Stock>> refreshStocksFromYfinance() async {
    try {
      final url = '$baseUrl/refresh';
      developer.log('🔄 Triggering yfinance refresh from: $url');
      
      final response = await http.post(
        Uri.parse(url),
        headers: {'Content-Type': 'application/json'},
      ).timeout(const Duration(seconds: 130)); // 2+ minutes for yfinance

      developer.log('Response status: ${response.statusCode}');
      developer.log('Response body: ${response.body}');

      if (response.statusCode == 200) {
        final jsonData = jsonDecode(response.body);
        final List<dynamic> data = jsonData['data'] ?? [];
        developer.log('✅ Refresh successful - Parsed ${data.length} stocks');
        return data.map((json) => Stock.fromJson(json)).toList();
      } else {
        throw Exception('Refresh failed: ${response.statusCode}');
      }
    } catch (e) {
      developer.log('❌ Error refreshing stocks: $e');
      throw Exception('Error: $e');
    }
  }

  static Future<Stock?> fetchStock(String symbol) async {
    try {
      final url = '$baseUrl/stocks/$symbol';
      developer.log('Fetching stock: $url');
      
      final response = await http.get(
        Uri.parse(url),
      ).timeout(const Duration(seconds: 10));

      developer.log('Response status: ${response.statusCode}');
      
      if (response.statusCode == 200) {
        return Stock.fromJson(jsonDecode(response.body));
      } else if (response.statusCode == 404) {
        developer.log('Stock not found: $symbol');
        return null;
      }
      throw Exception('Failed to load stock: ${response.statusCode}');
    } catch (e) {
      developer.log('Error fetching stock $symbol: $e');
      throw Exception('Error: $e');
    }
  }
}

// ==================== AUTH PAGE ====================
class AuthPage extends StatefulWidget {
  final VoidCallback onAuthenticated;
  const AuthPage({super.key, required this.onAuthenticated});

  @override
  State<AuthPage> createState() => _AuthPageState();
}

class _AuthPageState extends State<AuthPage>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  final _loginEmailController = TextEditingController();
  final _loginPasswordController = TextEditingController();
  final _signupEmailController = TextEditingController();
  final _signupPasswordController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    _loginEmailController.dispose();
    _loginPasswordController.dispose();
    _signupEmailController.dispose();
    _signupPasswordController.dispose();
    super.dispose();
  }

  void _handleLogin() {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (context) => OtpVerificationPage(
          onVerified: () {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (context) => MainNavigation()),
            );
          },
        ),
      ),
    );
  }

  void _handleSignup() {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (context) => OtpVerificationPage(
          onVerified: () {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (context) => MainNavigation()),
            );
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: Column(
          children: [
            SizedBox(height: 20),
            TabBar(
              controller: _tabController,
              indicatorColor: Colors.blueAccent,
              tabs: const [Tab(text: 'Login'), Tab(text: 'Signup')],
            ),
            Expanded(
              child: TabBarView(
                controller: _tabController,
                children: [_buildLoginForm(), _buildSignupForm()],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLoginForm() {
    return Center(
      child: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 36.0),
          child: Column(
            children: [
              Text(
                "Hey there!!",
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              SizedBox(height: 30),
              _buildTextField(_loginEmailController, "Email"),
              SizedBox(height: 16),
              _buildTextField(
                _loginPasswordController,
                "Password",
                isPassword: true,
              ),
              SizedBox(height: 32),
              Center(
                child: ElevatedButton(
                  onPressed: _handleLogin,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blueAccent,
                    padding: EdgeInsets.symmetric(horizontal: 50, vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: Text(
                    "Login",
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
                  ),
                ),
              ),
              SizedBox(height: 20),
              GestureDetector(
                onTap: () => _tabController.animateTo(1),
                child: Text(
                  "Don't have an account? Sign up",
                  style: TextStyle(
                    color: Colors.blueAccent,
                    fontSize: 14,
                    decoration: TextDecoration.underline,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSignupForm() {
    return Center(
      child: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 36.0),
          child: Column(
            children: [
              Text(
                "Welcome",
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              SizedBox(height: 30),
              _buildTextField(_signupEmailController, "Email"),
              SizedBox(height: 16),
              _buildTextField(
                _signupPasswordController,
                "Password",
                isPassword: true,
              ),
              SizedBox(height: 32),
              Center(
                child: ElevatedButton(
                  onPressed: _handleSignup,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blueAccent,
                    padding: EdgeInsets.symmetric(horizontal: 50, vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: Text(
                    "Sign Up",
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
                  ),
                ),
              ),
              SizedBox(height: 20),
              GestureDetector(
                onTap: () => _tabController.animateTo(0),
                child: Text(
                  "Already have an account? Sign in",
                  style: TextStyle(
                    color: Colors.blueAccent,
                    fontSize: 14,
                    decoration: TextDecoration.underline,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTextField(
    TextEditingController controller,
    String label, {
    bool isPassword = false,
  }) {
    return TextField(
      controller: controller,
      obscureText: isPassword,
      style: TextStyle(color: Colors.white),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: TextStyle(color: Colors.white70),
        enabledBorder: UnderlineInputBorder(
          borderSide: BorderSide(color: Colors.white54),
        ),
        focusedBorder: UnderlineInputBorder(
          borderSide: BorderSide(color: Colors.blueAccent),
        ),
      ),
    );
  }
}

// ==================== TRADING APP ====================
class TradingApp extends StatefulWidget {
  const TradingApp({super.key});

  @override
  State<TradingApp> createState() => _TradingAppState();
}

class _TradingAppState extends State<TradingApp> {
  bool _isAuthenticated = false;

  void _authenticate() {
    setState(() {
      _isAuthenticated = true;
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'TradingVista',
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark().copyWith(
        textTheme: GoogleFonts.poppinsTextTheme(ThemeData.dark().textTheme),
      ),
      home:
          _isAuthenticated
              ? MainNavigation()
              : AuthPage(onAuthenticated: _authenticate),
    );
  }
}

// ==================== MAIN NAVIGATION ====================
class MainNavigation extends StatefulWidget {
  const MainNavigation({super.key});

  @override
  MainNavigationState createState() => MainNavigationState();
}

class MainNavigationState extends State<MainNavigation> {
  int _selectedIndex = 0;

  final String username = "Jon";

  final List<Widget> _pages = [
    HomePage(),
    TradingBotPage(),
    InvestPage(),
    TaxesPage(),
  ];

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Hey, $username 👋',
          style: GoogleFonts.poppins(
            fontSize: 20,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      body: _pages[_selectedIndex],
      bottomNavigationBar: BottomNavigationBar(
        backgroundColor: Colors.black87,
        selectedItemColor: Colors.blueAccent,
        unselectedItemColor: Colors.grey,
        currentIndex: _selectedIndex,
        onTap: _onItemTapped,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Home'),
          BottomNavigationBarItem(icon: Icon(Icons.smart_toy), label: 'Bot'),
          BottomNavigationBarItem(
            icon: Icon(Icons.trending_up),
            label: 'Invest',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.receipt_long),
            label: 'Taxes',
          ),
        ],
      ),
    );
  }
}

// ==================== HOME PAGE ====================
class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final double totalValue = 15234.56;
  final double todaysPL = 213.45;
  final double investedAmount = 13000.00;

  // Real-time watchlist
  List<String> _watchlistSymbols = [
    'RELIANCE',
    'TCS',
    'INFY',
    'HDFCBANK',
    'ICICIBANK',
  ];

  List<Stock> _watchlistStocks = [];
  bool _isLoadingWatchlist = false;
  bool _isReloading = false;
  int _secondsUntilNextReload = 0;
  Timer? _cooldownTimer;

  // Profitable stocks
  List<Stock> _profitableStocks = [];
  bool _isLoadingProfitable = false;

  final TextEditingController _nameCtrl = TextEditingController();
  final TextEditingController _tickerCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadWatchlistData();
    _loadProfitableStocks();
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _tickerCtrl.dispose();
    _cooldownTimer?.cancel();
    super.dispose();
  }

  Future<void> _loadWatchlistData() async {
    if (_watchlistSymbols.isEmpty) return;

    setState(() {
      _isLoadingWatchlist = true;
    });

    try {
      final allStocks = await StockApiService.fetchAllStocks();
      final watchlistData = allStocks
          .where((stock) => _watchlistSymbols.contains(stock.symbol))
          .toList();

      setState(() {
        _watchlistStocks = watchlistData;
        _isLoadingWatchlist = false;
      });
    } catch (e) {
      setState(() {
        _isLoadingWatchlist = false;
      });
      _showErrorSnackbar('Failed to load watchlist: $e');
    }
  }

  Future<void> _loadProfitableStocks() async {
    setState(() {
      _isLoadingProfitable = true;
    });

    try {
      final allStocks = await StockApiService.fetchAllStocks();
      final profitable = allStocks
          .where((stock) => stock.percentChange > 0)
          .toList()
        ..sort((a, b) => b.percentChange.compareTo(a.percentChange));

      setState(() {
        _profitableStocks = profitable.take(5).toList();
        _isLoadingProfitable = false;
      });
    } catch (e) {
      setState(() {
        _isLoadingProfitable = false;
      });
    }
  }

  Future<void> _reloadWatchlistData() async {
    if (_secondsUntilNextReload > 0) {
      _showErrorSnackbar(
        'Please wait ${_secondsUntilNextReload}s before reloading',
      );
      return;
    }

    setState(() {
      _isReloading = true;
    });

    try {
      // This now triggers yfinance update + fetches fresh data
      final allStocks = await StockApiService.refreshStocksFromYfinance();
      
      final watchlistData = allStocks
          .where((stock) => _watchlistSymbols.contains(stock.symbol))
          .toList();

      final profitable = allStocks
          .where((stock) => stock.percentChange > 0)
          .toList()
        ..sort((a, b) => b.percentChange.compareTo(a.percentChange));

      setState(() {
        _watchlistStocks = watchlistData;
        _profitableStocks = profitable.take(5).toList();
        _isReloading = false;
      });

      _showSuccessSnackbar('✅ Data refreshed from yfinance!');
      _startCooldownTimer();
    } catch (e) {
      _showErrorSnackbar('Reload failed: $e');
      developer.log('Reload error: $e');
    } finally {
      setState(() {
        _isReloading = false;
      });
    }
  }

  void _startCooldownTimer() {
    _cooldownTimer?.cancel();
    setState(() {
      _secondsUntilNextReload = 300;
    });

    _cooldownTimer = Timer.periodic(Duration(seconds: 1), (timer) {
      setState(() {
        _secondsUntilNextReload--;
      });

      if (_secondsUntilNextReload <= 0) {
        timer.cancel();
      }
    });
  }

  void _showAddStockDialog() {
    _tickerCtrl.clear();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF1E1E2E),
        title: Text(
          'Add to Watchlist',
          style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: _tickerCtrl,
              decoration: const InputDecoration(labelText: 'Stock Symbol (e.g., RELIANCE)'),
              textCapitalization: TextCapitalization.characters,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              final ticker = _tickerCtrl.text.trim().toUpperCase();
              if (ticker.isNotEmpty) {
                final stock = await StockApiService.fetchStock(ticker);
                if (stock != null) {
                  setState(() {
                    if (!_watchlistSymbols.contains(ticker)) {
                      _watchlistSymbols.add(ticker);
                      _watchlistStocks.add(stock);
                    }
                  });
                  Navigator.of(ctx).pop();
                  _showSuccessSnackbar('$ticker added to watchlist!');
                } else {
                  _showErrorSnackbar('Stock not found!');
                }
              }
            },
            child: const Text('Add'),
          ),
        ],
      ),
    );
  }

  void _removeFromWatchlist(String symbol) {
    setState(() {
      _watchlistSymbols.removeWhere((s) => s == symbol);
      _watchlistStocks.removeWhere((stock) => stock.symbol == symbol);
    });
  }

  void _showErrorSnackbar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.redAccent,
        duration: const Duration(seconds: 3),
      ),
    );
  }

  void _showSuccessSnackbar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.greenAccent,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildPortfolioCard(),
          const SizedBox(height: 24),
          _buildWatchlistHeader(),
          const SizedBox(height: 12),
          _buildWatchlistContent(),
          const SizedBox(height: 24),
          Text(
            "Profitable Stocks",
            style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 12),
          _buildProfitableStocksSection(),
          const SizedBox(height: 24),
        ],
      ),
    );
  }

  Widget _buildWatchlistHeader() {
    String reloadButtonText = 'Reload';
    if (_isReloading) {
      reloadButtonText = 'Loading...';
    } else if (_secondsUntilNextReload > 0) {
      reloadButtonText = '${_secondsUntilNextReload}s';
    }

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          'Watchlist (${_watchlistStocks.length})',
          style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.w600),
        ),
        Row(
          children: [
            ElevatedButton.icon(
              onPressed: _secondsUntilNextReload > 0 || _isReloading
                  ? null
                  : _reloadWatchlistData,
              icon: _isReloading
                  ? SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : Icon(Icons.refresh),
              label: Text(reloadButtonText),
              style: ElevatedButton.styleFrom(
                backgroundColor: _secondsUntilNextReload > 0 || _isReloading
                    ? const Color.fromARGB(255, 11, 10, 10)
                    : Colors.blueAccent,
                foregroundColor: Colors.white,
              ),
            ),
            const SizedBox(width: 8),
            IconButton(
              tooltip: 'Add stock',
              onPressed: _showAddStockDialog,
              icon: const Icon(Icons.add),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildWatchlistContent() {
    if (_isLoadingWatchlist) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 40),
          child: CircularProgressIndicator(),
        ),
      );
    }

    if (_watchlistStocks.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 40),
          child: Column(
            children: [
              Icon(Icons.trending_up, size: 48, color: Colors.white54),
              const SizedBox(height: 16),
              Text(
                'No stocks in watchlist',
                style: GoogleFonts.poppins(color: Colors.white54),
              ),
              const SizedBox(height: 8),
              Text(
                'Tap + to add your first stock',
                style: GoogleFonts.poppins(fontSize: 12, color: Colors.white38),
              ),
            ],
          ),
        ),
      );
    }

    return Column(
      children: List.generate(
        _watchlistStocks.length,
        (i) => _buildWatchlistTile(_watchlistStocks[i], i),
      ),
    );
  }

  Widget _buildWatchlistTile(Stock stock, int index) {
    final isUp = stock.percentChange >= 0;
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 6),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFF2A2A3D),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          CircleAvatar(
            backgroundColor: isUp ? Colors.greenAccent : Colors.redAccent,
            radius: 6,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  stock.company,
                  style: GoogleFonts.poppins(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                Text(
                  stock.symbol,
                  style: GoogleFonts.poppins(fontSize: 12, color: Colors.white54),
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '₹${stock.close.toStringAsFixed(2)}',
                style: GoogleFonts.poppins(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                ),
              ),
              Text(
                '${isUp ? '+' : ''}${stock.percentChange.toStringAsFixed(2)}%',
                style: GoogleFonts.poppins(
                  fontSize: 12,
                  color: isUp ? Colors.greenAccent : Colors.redAccent,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(width: 8),
          IconButton(
            tooltip: 'Remove',
            onPressed: () => _removeFromWatchlist(stock.symbol),
            icon: const Icon(Icons.delete_outline, color: Colors.white70),
          ),
        ],
      ),
    );
  }

  Widget _buildProfitableStocksSection() {
    if (_isLoadingProfitable) {
      return SizedBox(
        height: 120,
        child: Center(child: CircularProgressIndicator()),
      );
    }

    if (_profitableStocks.isEmpty) {
      return SizedBox(
        height: 120,
        child: Center(
          child: Text(
            'No profitable stocks available',
            style: GoogleFonts.poppins(color: Colors.white54),
          ),
        ),
      );
    }

    return SizedBox(
      height: 120,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: _profitableStocks.length,
        separatorBuilder: (_, __) => const SizedBox(width: 12),
        itemBuilder: (context, i) => _buildProfitableStockCard(_profitableStocks[i]),
      ),
    );
  }

  Widget _buildProfitableStockCard(Stock stock) {
    final bool isUp = stock.percentChange >= 0;
    
    // Calculate width: base 180, grows only if company name is long (>15 chars)
    final textLength = stock.company.length;
    double cardWidth = 180.0; // default width
    
    if (textLength > 15) {
      // Only grow if name is longer than 15 characters
      cardWidth = 180.0 + ((textLength - 15) * 4.0);
      cardWidth = cardWidth.clamp(180.0, 280.0); // cap at 280
    }
    
    return Container(
      width: cardWidth,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFF2A2A3D),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            stock.symbol,
            style: GoogleFonts.poppins(fontSize: 12, color: Colors.white70),
          ),
          const SizedBox(height: 4),
          Text(
            stock.company,
            style: GoogleFonts.poppins(
              fontSize: 14,
              fontWeight: FontWeight.w600,
            ),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          const Spacer(),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '₹${stock.close.toStringAsFixed(2)}',
                style: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.w500),
              ),
              Text(
                '${isUp ? '+' : ''}${stock.percentChange.toStringAsFixed(2)}%',
                style: GoogleFonts.poppins(
                  fontSize: 12,
                  color: isUp ? Colors.greenAccent : Colors.redAccent,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildPortfolioCard() {
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      color: const Color(0xFF1E1E2E),
      elevation: 4,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Portfolio Summary',
              style: GoogleFonts.poppins(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Total Value', style: _labelStyle()),
                Text('\$${totalValue.toStringAsFixed(2)}', style: _valueStyle()),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Today\'s P&L', style: _labelStyle()),
                Text(
                  '+\$${todaysPL.toStringAsFixed(2)}',
                  style: _valueStyle(color: Colors.greenAccent),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Invested Amount', style: _labelStyle()),
                Text('\$${investedAmount.toStringAsFixed(2)}', style: _valueStyle()),
              ],
            ),
          ],
        ),
      ),
    );
  }

  TextStyle _labelStyle() =>
      GoogleFonts.poppins(fontSize: 14, color: Colors.white70);

  TextStyle _valueStyle({Color color = Colors.white}) =>
      GoogleFonts.poppins(
        fontSize: 14,
        fontWeight: FontWeight.w500,
        color: color,
      );
}