import 'package:material_ui/material_ui.dart';

import '../models/meal.dart';
import '../services/meal_service.dart';
import '../widgets/meal_card.dart';
import 'recipe_detail_screen.dart';

class MealsScreen extends StatefulWidget {
  final String category;

  const MealsScreen({
    super.key,
    required this.category,
  });

  @override
  State<MealsScreen> createState() => _MealsScreenState();
}

class _MealsScreenState extends State<MealsScreen> {
  final MealService mealService = MealService();
  final TextEditingController searchController =
  TextEditingController();

  List<Meal> meals = [];
  bool isLoading = true;
  String? errorMessage;
  int requestNumber = 0;

  @override
  void initState() {
    super.initState();
    loadMeals();
  }

  Future<void> loadMeals() async {
    final currentRequest = ++requestNumber;

    setState(() {
      isLoading = true;
      errorMessage = null;
    });

    try {
      final result = await mealService.getMealsByCategory(
        widget.category,
      );

      if (!mounted || currentRequest != requestNumber) return;

      setState(() {
        meals = result;
        isLoading = false;
      });
    } catch (error) {
      if (!mounted || currentRequest != requestNumber) return;

      setState(() {
        errorMessage = 'Не може да се вчитаат рецептите.';
        isLoading = false;
      });
    }
  }

  Future<void> searchMeals(String query) async {
    if (query.trim().isEmpty) {
      loadMeals();
      return;
    }

    final currentRequest = ++requestNumber;

    setState(() {
      isLoading = true;
      errorMessage = null;
    });

    try {
      final result = await mealService.searchMeals(
        query.trim(),
        widget.category,
      );

      if (!mounted || currentRequest != requestNumber) return;

      setState(() {
        meals = result;
        isLoading = false;
      });
    } catch (error) {
      if (!mounted || currentRequest != requestNumber) return;

      setState(() {
        errorMessage = 'Грешка при пребарување.';
        isLoading = false;
      });
    }
  }

  void openRecipe(Meal meal) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => RecipeDetailScreen(
          mealId: meal.id,
        ),
      ),
    );
  }

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;

    final crossAxisCount = screenWidth > 1100
        ? 4
        : screenWidth > 600
        ? 3
        : 2;

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.category),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              controller: searchController,
              onChanged: searchMeals,
              decoration: InputDecoration(
                hintText: 'Пребарај рецепти...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: IconButton(
                  icon: const Icon(Icons.clear),
                  onPressed: () {
                    searchController.clear();
                    loadMeals();
                  },
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ),
          Expanded(
            child: isLoading
                ? const Center(
              child: CircularProgressIndicator(),
            )
                : errorMessage != null
                ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(errorMessage!),
                  const SizedBox(height: 12),
                  ElevatedButton(
                    onPressed: loadMeals,
                    child: const Text('Обиди се повторно'),
                  ),
                ],
              ),
            )
                : meals.isEmpty
                ? const Center(
              child: Text('Нема пронајдени рецепти.'),
            )
                : GridView.builder(
              padding: const EdgeInsets.all(12),
              gridDelegate:
              SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: crossAxisCount,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                mainAxisExtent: 210,
              ),
              itemCount: meals.length,
              itemBuilder: (context, index) {
                final meal = meals[index];

                return MealCard(
                  meal: meal,
                  onTap: () => openRecipe(meal),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
