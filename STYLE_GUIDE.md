# Code Style Guide & Development Standards

## 📝 Dart/Flutter Code Style

### Naming Conventions

- **Classes**: `PascalCase` (e.g., `DetectionResult`, `HomeScreen`)
- **Files**: `snake_case` (e.g., `detection_result.dart`, `home_screen.dart`)
- **Variables & Functions**: `camelCase` (e.g., `detectionResult`, `getImageBytes()`)
- **Constants**: `camelCase` (e.g., `appTitle`, `defaultSpacing`)
- **Private members**: Prefix dengan underscore (e.g., `_controller`, `_animationDuration`)

### Code Organization

```dart
// 1. Imports (organize: dart, packages, relative)
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../models/detection_result.dart';
import '../../../providers/app_providers.dart';

// 2. Class declaration & documentation
/// Dokumentasi tentang class
class MyWidget extends StatelessWidget {
  // 3. Constants
  static const String defaultLabel = 'Label';

  // 4. Properties
  final String title;
  final VoidCallback? onTap;

  // 5. Constructors
  const MyWidget({
    Key? key,
    required this.title,
    this.onTap,
  }) : super(key: key);

  // 6. Methods (build last untuk Widgets)
  void _privateMethod() {
    // Implementation
  }

  @override
  Widget build(BuildContext context) {
    return Container();
  }
}
```

### Formatting

- **Indentation**: 2 spaces (Flutter standard)
- **Line length**: Max 80 characters untuk readability
- **Trailing commas**: Gunakan untuk multi-line arguments
- **Spacing**:
  - 1 blank line antar methods
  - 2 blank lines antar classes

### Comments & Documentation

````dart
// Single-line comments untuk implementasi detail
// Use short comments

/// Dokumentasi kelas/function dengan triple slash
/// Jelaskan parameter dan return value
///
/// Example:
/// ```dart
/// final result = myFunction(param: 'value');
/// ```
class MyClass {
  /// Get formatted result string
  String get formattedResult => 'Result: $result';
}

// TODO: Future implementation
// FIXME: Known issue that needs fixing
// NOTE: Important note about implementation
````

### Best Practices

#### 1. **Null Safety**

```dart
// ✅ Good
String? getName() => _name;
List<String> getNames() => _names ?? [];

// ❌ Avoid
String getName() => _name ?? '';
```

#### 2. **Type Annotations**

```dart
// ✅ Good - explicit types
Future<DetectionResult> detectFruit(Uint8List imageBytes) async {
  // ...
}

// ❌ Avoid - implicit types
var result = detectFruit(bytes);
```

#### 3. **Error Handling**

```dart
// ✅ Good
try {
  final result = await service.detectFruit(imageBytes);
  // Handle result
} catch (e) {
  print('Error detecting fruit: $e');
  // Handle error appropriately
}

// ❌ Avoid
try {
  await service.detectFruit(imageBytes);
} catch (e) {
  // Silent failure
}
```

#### 4. **Async/Await**

```dart
// ✅ Good
Future<void> loadData() async {
  try {
    final data = await service.getData();
    setState(() => _data = data);
  } catch (e) {
    _showError(e);
  }
}

// ❌ Avoid
void loadData() {
  service.getData().then((data) {
    // Nested callbacks
  }).catchError((e) {
    // Error handling
  });
}
```

#### 5. **Widget Building**

```dart
// ✅ Good - extract helper methods
@override
Widget build(BuildContext context) {
  return Column(
    children: [
      _buildHeader(context),
      _buildContent(context),
      _buildFooter(context),
    ],
  );
}

Widget _buildHeader(BuildContext context) {
  return Text('Header');
}

// ❌ Avoid - huge build method
@override
Widget build(BuildContext context) {
  return Column(
    children: [
      // 200 lines of widget tree
    ],
  );
}
```

#### 6. **State Management (Riverpod)**

```dart
// ✅ Good
class MyWidget extends ConsumerWidget {
  const MyWidget({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final data = ref.watch(myProvider);

    return data.when(
      data: (value) => _buildSuccess(value),
      loading: () => const LoadingIndicator(),
      error: (err, st) => _buildError(err),
    );
  }
}

// ❌ Avoid
class MyWidget extends StatelessWidget {
  // Manual state management
}
```

## 📐 UI/UX Standards

### Spacing & Layout

```dart
// Use AppConstants for consistency
Padding(
  padding: const EdgeInsets.all(AppConstants.spacing16),
  child: child,
)

// Grid layout: 8pt baseline
SizedBox(height: AppConstants.spacing8);  // 8px
SizedBox(height: AppConstants.spacing16); // 16px
SizedBox(height: AppConstants.spacing24); // 24px
```

### Colors

```dart
// Always use AppColors constants
Container(
  color: AppColors.primary,           // ✅
  // color: Color(0xFF2B6CB0),         // ❌ Avoid hardcoding
)

// Status colors sesuai dengan status
_getColorByStatus(status) {
  switch (status) {
    case 'Fresh': return AppColors.fresh;
    case 'Ripe': return AppColors.ripe;
    case 'Overripe': return AppColors.overripe;
    default: return AppColors.primary;
  }
}
```

### Typography

```dart
// Use Theme text styles
Text(
  'Title',
  style: Theme.of(context).textTheme.headlineMedium,
)

// Custom text style
Text(
  'Custom',
  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
    color: AppColors.primary,
    fontWeight: FontWeight.w600,
  ),
)
```

### Reusable Components

```dart
// Gunakan custom widgets untuk konsistensi
CustomButton(
  label: 'Click Me',
  onPressed: () => {},
)

CustomCard(
  child: content,
)

StatusBadge(status: 'Fresh')

ConfidenceIndicator(confidence: 0.92)
```

## 🧪 Testing Standards

### Unit Tests

```dart
void main() {
  group('Feature Name', () {
    late ServiceClass service;

    setUp(() {
      service = ServiceClass();
    });

    tearDown(() {
      // Cleanup
    });

    test('specific behavior description', () {
      // Arrange
      final input = 'test';

      // Act
      final result = service.method(input);

      // Assert
      expect(result, expectedValue);
    });
  });
}
```

### Widget Tests

```dart
testWidgets('Widget renders correctly', (WidgetTester tester) async {
  // Arrange
  await tester.pumpWidget(
    const MaterialApp(home: MyWidget()),
  );

  // Act & Assert
  expect(find.text('Expected Text'), findsOneWidget);

  await tester.tap(find.byIcon(Icons.button));
  await tester.pumpAndSettle();

  expect(find.text('After Tap'), findsOneWidget);
});
```

## 🔄 Git Workflow

### Commit Messages

```
feat: Add user authentication
fix: Fix null pointer exception in detection
docs: Update README with setup instructions
refactor: Extract widget building logic
test: Add unit tests for detection service
chore: Update dependencies
```

### Branch Naming

- `feature/` - New features
- `fix/` - Bug fixes
- `refactor/` - Code refactoring
- `docs/` - Documentation updates
- `test/` - Adding tests

## ✅ Pre-commit Checklist

- [ ] Code formatted (`dart format`)
- [ ] No lint warnings (`flutter analyze`)
- [ ] Tests pass (`flutter test`)
- [ ] Null safety enabled
- [ ] No hardcoded values (use constants)
- [ ] Comments added for complex logic
- [ ] Accessibility considered (contrast, sizes)
- [ ] No console prints in production code
- [ ] Git commit message follows convention

## 📚 Documentation

### README Requirements

- Overview & features
- Tech stack
- Project structure
- Setup instructions
- Usage examples
- Integration points
- Known limitations

### Code Comments

- Document WHY, not WHAT
- Keep comments up-to-date
- Use FIXME, TODO, NOTE tags
- Add documentation for public APIs

## 🎯 Code Review Checklist

- [ ] Code follows style guide
- [ ] No hardcoded values
- [ ] Proper error handling
- [ ] Tests added/updated
- [ ] Documentation updated
- [ ] No performance issues
- [ ] Accessibility considered
- [ ] Security implications reviewed

---

**Remember**: Write code for humans first, machines second.
