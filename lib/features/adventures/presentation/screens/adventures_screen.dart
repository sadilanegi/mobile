import 'package:flutter/material.dart';
import 'package:tomoboshi/features/adventures/presentation/widgets/adventure_card.dart';
import 'package:tomoboshi/features/adventures/data/models/adventure_model.dart';
import 'package:tomoboshi/features/adventures/data/repositories/adventure_repository.dart';

class AdventuresScreen extends StatefulWidget {
  const AdventuresScreen({super.key});

  @override
  State<AdventuresScreen> createState() => _AdventuresScreenState();
}

class _AdventuresScreenState extends State<AdventuresScreen> {
  int _selectedTabIndex = 0;
  final List<String> _tabs = ['Not Started', 'In Progress', 'Completed'];

  final AdventureRepository _repository = AdventureRepository();
  List<AdventureModel> _adventures = [];
  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _fetchAdventures();
  }

  Future<void> _fetchAdventures() async {
    // Only show full-screen loader if we have no data
    if (_adventures.isEmpty) {
      setState(() {
        _isLoading = true;
        _errorMessage = null;
      });
    }

    try {
      final adventures = await _repository.fetchAdventures();
      if (mounted) {
        setState(() {
          _adventures = adventures;
          _isLoading = false;
          _errorMessage = null;
        });
      }
    } catch (e) {
      if (mounted) {
        // If we have data, show snackbar instead of full error screen
        if (_adventures.isNotEmpty) {
          setState(() {
            _isLoading = false;
          });
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: const Text(
                'Could not update adventures. Please try again.',
                style: TextStyle(color: Colors.white),
              ),
              backgroundColor: const Color(0xFF333333),
              behavior: SnackBarBehavior.floating,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
              margin: const EdgeInsets.all(16),
              duration: const Duration(seconds: 3),
            ),
          );
        } else {
          // No data, show error screen
          setState(() {
            _errorMessage = e.toString();
            _isLoading = false;
          });
        }
      }
    }
  }

  List<AdventureModel> get _filteredAdventures {
    final statusMap = {0: 'not_started', 1: 'in_progress', 2: 'completed'};
    final selectedStatus = statusMap[_selectedTabIndex];
    return _adventures
        .where((adventure) => adventure.status.state == selectedStatus)
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 10),
              // Brand Logo
              Image.asset(
                'assets/adventure_header.png',
                height: 18,
                fit: BoxFit.contain,
              ),
              const SizedBox(height: 25),
              // Segmented Tab Bar
              Container(
                height: 49, // Slightly taller for pill shape
                width: 420,
                // Removed padding so child can take full height
                decoration: BoxDecoration(
                  color: const Color(0xFFF5C542),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Row(
                  children: List.generate(_tabs.length, (index) {
                    final isSelected = _selectedTabIndex == index;
                    return Expanded(
                      child: GestureDetector(
                        onTap: () {
                          setState(() {
                            _selectedTabIndex = index;
                          });
                        },
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 0),
                          height: 49,
                          decoration: BoxDecoration(
                            color: isSelected
                                ? Colors.black
                                : Colors.transparent,
                            borderRadius: BorderRadius.circular(16),
                            boxShadow: isSelected
                                ? [
                                    BoxShadow(
                                      color: Colors.black.withOpacity(0.4),
                                      blurRadius: 10,
                                      offset: const Offset(0, 4),
                                    ),
                                  ]
                                : [],
                          ),
                          alignment: Alignment.center,
                          child: Text(
                            _tabs[index],
                            style: TextStyle(
                              color: isSelected
                                  ? const Color(0xFFF5C542)
                                  : const Color.fromARGB(255, 0, 0, 0),
                              fontWeight: isSelected
                                  ? FontWeight.bold
                                  : FontWeight.w600,
                              fontSize: 14,
                            ),
                          ),
                        ),
                      ),
                    );
                  }),
                ),
              ),
              const SizedBox(height: 20),
              // Title
              const Text(
                'Adventures',
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.bold,
                  color: Colors.black,
                ),
              ),
              const SizedBox(height: 16),
              // Adventure Cards List
              Expanded(child: _buildContent()),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildContent() {
    // Loading State
    if (_isLoading) {
      return const Center(
        child: CircularProgressIndicator(
          valueColor: AlwaysStoppedAnimation<Color>(Color(0xFFF5C542)),
        ),
      );
    }

    // Error State
    if (_errorMessage != null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.error_outline, size: 80, color: Colors.red[300]),
            const SizedBox(height: 16),
            Text(
              'Failed to load adventures',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.grey[800],
              ),
            ),
            const SizedBox(height: 8),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 32),
              child: Text(
                _errorMessage!,
                style: TextStyle(fontSize: 14, color: Colors.grey[600]),
                textAlign: TextAlign.center,
              ),
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: _fetchAdventures,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFF5C542),
                foregroundColor: Colors.black,
                padding: const EdgeInsets.symmetric(
                  horizontal: 32,
                  vertical: 12,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: const Text(
                'Retry',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),
      );
    }

    // Empty State
    if (_filteredAdventures.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.explore_off, size: 80, color: Colors.grey[300]),
            const SizedBox(height: 16),
            Text(
              'No adventures ${_tabs[_selectedTabIndex].toLowerCase()}',
              style: TextStyle(fontSize: 16, color: Colors.grey[600]),
            ),
          ],
        ),
      );
    }

    // Success State - Show Cards with Pull to Refresh
    return RefreshIndicator(
      onRefresh: _fetchAdventures,
      color: const Color(0xFFF5C542),
      child: ListView.builder(
        itemCount: _filteredAdventures.length,
        itemBuilder: (context, index) {
          final adventure = _filteredAdventures[index];
          return AdventureCard(
            title: adventure.title,
            description: adventure.description,
            validityPeriod: adventure.validity.formatted,
            flagsCollected: adventure.progress.captured,
            totalFlags: adventure.progress.total,
            status: adventure.status.state,
            onTap: () {
              // TODO: Navigate to adventure details
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('Opening ${adventure.title}...'),
                  backgroundColor: const Color(0xFFF5C542),
                ),
              );
            },
          );
        },
      ),
    );
  } 
}
