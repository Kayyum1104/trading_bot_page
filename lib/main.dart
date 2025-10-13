import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'otp_verification_page.dart';
import 'taxes_page.dart';
import 'investpage.dart';
import 'trading_bot_page.dart';

void main() {
  runApp(TradingApp());
}
// Import your main navigation screen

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
    // Navigate to OTP verification page on login
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder:
            (context) => OtpVerificationPage(
              onVerified: () {
                // Navigate to MainNavigation page once OTP is verified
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
    // Navigate to OTP verification page on signup
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder:
            (context) => OtpVerificationPage(
              onVerified: () {
                // Navigate to MainNavigation page once OTP is verified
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
                  onPressed: _handleLogin, // Navigate to OTP page on login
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
                  onPressed: _handleSignup, // Navigate to OTP page on signup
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

class MainNavigation extends StatefulWidget {
  const MainNavigation({super.key});

  @override
  MainNavigationState createState() => MainNavigationState();
}

class MainNavigationState extends State<MainNavigation> {
  int _selectedIndex = 0;

  final String username = "Jon"; // replace with dynamic value if needed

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

// -------------------- HOME PAGE --------------------

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final double totalValue = 15234.56;
  final double todaysPL = 213.45;
  final double investedAmount = 13000.00;

  final List<Map<String, dynamic>> _watchlist = [
    {"name": "Apple", "ticker": "AAPL", "price": 189.21, "change": 1.25},
    {"name": "Tesla", "ticker": "TSLA", "price": 712.34, "change": -2.13},
    {"name": "Amazon", "ticker": "AMZN", "price": 128.95, "change": 0.76},
    {"name": "Google", "ticker": "GOOGL", "price": 2741.96, "change": -1.58},
  ];

  final TextEditingController _nameCtrl = TextEditingController();
  final TextEditingController _tickerCtrl = TextEditingController();

  @override
  void dispose() {
    _nameCtrl.dispose();
    _tickerCtrl.dispose();
    super.dispose();
  }

  void _showAddStockDialog() {
    _nameCtrl.clear();
    _tickerCtrl.clear();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF1E1E2E),
        title: Text('Add to Watchlist', style: GoogleFonts.poppins(fontWeight: FontWeight.w600)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: _nameCtrl,
              decoration: const InputDecoration(labelText: 'Stock Name'),
            ),
            TextField(
              controller: _tickerCtrl,
              decoration: const InputDecoration(labelText: 'Ticker (e.g., AAPL)'),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              final name = _nameCtrl.text.trim();
              final ticker = _tickerCtrl.text.trim().toUpperCase();
              if (name.isNotEmpty && ticker.isNotEmpty) {
                setState(() {
                  _watchlist.add({
                    "name": name,
                    "ticker": ticker,
                    "price": 0.00,
                    "change": 0.00,
                  });
                });
                Navigator.of(ctx).pop();
              }
            },
            child: const Text('Add'),
          ),
        ],
      ),
    );
  }

  void _removeFromWatchlist(int index) {
    setState(() {
      _watchlist.removeAt(index);
    });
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
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                "Watchlist",
                style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.w600),
              ),
              IconButton(
                tooltip: 'Add stock',
                onPressed: _showAddStockDialog,
                icon: const Icon(Icons.add),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Column(
            children: List.generate(_watchlist.length, (i) => _buildWatchlistTile(_watchlist[i], i)),
          ),
          const SizedBox(height: 24),
          Text(
            "Profitable Stocks",
            style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: 120,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: _profitableStocks.length,
              separatorBuilder: (_, __) => const SizedBox(width: 12),
              itemBuilder: (context, i) => _buildProfitableStockCard(_profitableStocks[i]),
            ),
          ),
        ],
      ),
    );
  }

  final List<Map<String, dynamic>> _profitableStocks = [
    {"ticker": "NVDA", "name": "NVIDIA", "price": 112.34, "change": 3.85},
    {"ticker": "META", "name": "Meta", "price": 482.10, "change": 2.12},
    {"ticker": "AAPL", "name": "Apple", "price": 189.21, "change": 1.25},
    {"ticker": "MSFT", "name": "Microsoft", "price": 428.05, "change": 1.02},
    {"ticker": "NFLX", "name": "Netflix", "price": 640.22, "change": 2.91},
  ];

  Widget _buildProfitableStockCard(Map<String, dynamic> s) {
    final bool isUp = (s["change"] ?? 0) >= 0;
    return Container(
      width: 180,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFF2A2A3D),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(s["ticker"], style: GoogleFonts.poppins(fontSize: 12, color: Colors.white70)),
          const SizedBox(height: 4),
          Text(s["name"], style: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.w600)),
          const Spacer(),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text("\$${(s["price"] ?? 0).toStringAsFixed(2)}",
                  style: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.w500)),
              Text(
                "${isUp ? "+" : ""}${(s["change"] ?? 0).toStringAsFixed(2)}%",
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
            Text("Portfolio Summary",
              style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.w600, color: Colors.white),
            ),
            const SizedBox(height: 16),
            Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
              Text("Total Value", style: _labelStyle()),
              Text("\$${totalValue.toStringAsFixed(2)}", style: _valueStyle()),
            ]),
            const SizedBox(height: 10),
            Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
              Text("Today's P&L", style: _labelStyle()),
              Text("+\$${todaysPL.toStringAsFixed(2)}", style: _valueStyle(color: Colors.greenAccent)),
            ]),
            const SizedBox(height: 10),
            Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
              Text("Invested Amount", style: _labelStyle()),
              Text("\$${investedAmount.toStringAsFixed(2)}", style: _valueStyle()),
            ]),
          ],
        ),
      ),
    );
  }

  Widget _buildWatchlistTile(Map<String, dynamic> stock, int index) {
    final bool isUp = (stock["change"] ?? 0) >= 0;
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 6),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFF2A2A3D),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          CircleAvatar(backgroundColor: isUp ? Colors.green : Colors.red, radius: 6),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(stock["name"], style: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.w500)),
                Text(stock["ticker"], style: GoogleFonts.poppins(fontSize: 12, color: Colors.white54)),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text("\$${(stock["price"] ?? 0).toStringAsFixed(2)}", style: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.w500)),
              Text(
                "${isUp ? "+" : ""}${(stock["change"] ?? 0).toStringAsFixed(2)}%",
                style: GoogleFonts.poppins(fontSize: 12, color: isUp ? Colors.greenAccent : Colors.redAccent),
              ),
            ],
          ),
          const SizedBox(width: 8),
          IconButton(
            tooltip: 'Remove',
            onPressed: () => _removeFromWatchlist(index),
            icon: const Icon(Icons.delete_outline, color: Colors.white70),
          ),
        ],
      ),
    );
  }

  TextStyle _labelStyle() => GoogleFonts.poppins(fontSize: 14, color: Colors.white70);

  TextStyle _valueStyle({Color color = Colors.white}) => GoogleFonts.poppins(
        fontSize: 14,
        fontWeight: FontWeight.w500,
        color: color,
      );
}

// class TradingBotPage extends StatelessWidget {
//   const TradingBotPage({super.key});

//   @override
//   Widget build(BuildContext context) {
//     return Center(
//       child: Text('Trading Bot Page', style: GoogleFonts.poppins(fontSize: 20)),
//     );
//   }
// }
