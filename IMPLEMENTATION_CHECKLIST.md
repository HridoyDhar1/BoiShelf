# BoiShelf Refactoring Implementation Checklist

Use this checklist to track your progress through the refactoring.

---

## ✅ Phase 1: Setup (COMPLETED)

- [x] Update `pubspec.yaml` with BLoC dependencies
  - [x] `flutter_bloc: ^8.1.5`
  - [x] `bloc: ^8.1.4`
  - [x] `equatable: ^2.0.5`
  - [x] `get_it: ^7.6.0`

- [x] Create core utilities
  - [x] `lib/core/utils/exceptions.dart`
  - [x] `lib/core/utils/failures.dart`
  - [x] `lib/core/utils/result.dart`

- [x] Create `lib/injection_container.dart`
  - [x] Auth feature setup
  - [x] Home feature setup (partial)
  - [x] Explore feature setup (stub)
  - [x] Profile feature setup (stub)
  - [x] Saved feature setup (stub)

- [x] Create directory structure for all features
  - [x] `lib/features/auth/{domain,data,presentation}`
  - [x] `lib/features/home/{domain,data,presentation}`
  - [x] `lib/features/explore/{domain,data,presentation}`
  - [x] `lib/features/profile/{domain,data,presentation}`
  - [x] `lib/features/saved/{domain,data,presentation}`

---

## 🟡 Phase 2: Auth Feature (COMPLETED)

### Domain Layer
- [x] `lib/features/auth/domain/entities/user_entity.dart`
- [x] `lib/features/auth/domain/repositories/auth_repository.dart`
- [x] `lib/features/auth/domain/usecases/login_use_case.dart`
- [x] `lib/features/auth/domain/usecases/signup_use_case.dart`
- [x] `lib/features/auth/domain/usecases/logout_use_case.dart`

### Data Layer
- [x] `lib/features/auth/data/models/user_model.dart`
- [x] `lib/features/auth/data/datasources/auth_remote_data_source.dart`
- [x] `lib/features/auth/data/repositories/auth_repository_impl.dart`
- [x] Run: `flutter pub run build_runner build` (generates `user_model.g.dart`)

### Presentation Layer
- [x] `lib/features/auth/presentation/bloc/auth_event.dart`
- [x] `lib/features/auth/presentation/bloc/auth_state.dart`
- [x] `lib/features/auth/presentation/bloc/auth_bloc.dart`
- [ ] Create `lib/features/auth/presentation/pages/login_page.dart`
- [ ] Create `lib/features/auth/presentation/pages/signup_page.dart`
- [ ] Update old auth screens to use new BLoC

---

## 🟡 Phase 3: Home Feature (PARTIAL)

### Domain Layer
- [x] `lib/features/home/domain/entities/book_entity.dart`
- [x] `lib/features/home/domain/repositories/home_repository.dart`
- [x] `lib/features/home/domain/usecases/get_books_use_case.dart`

### Data Layer
- [x] `lib/features/home/data/models/book_model.dart`
- [x] `lib/features/home/data/datasources/home_remote_data_source.dart`
- [x] `lib/features/home/data/repositories/home_repository_impl.dart`
- [x] Run: `flutter pub run build_runner build` (generates `book_model.g.dart`)

### Presentation Layer
- [x] `lib/features/home/presentation/bloc/home_event.dart`
- [x] `lib/features/home/presentation/bloc/home_state.dart`
- [x] `lib/features/home/presentation/bloc/home_bloc.dart`
- [ ] Refactor `lib/feature/home/presentation/screen/home_screen.dart` to use BLoC
- [ ] Migrate top seller functionality to Home domain/data
- [ ] Migrate chatbot feature to separate feature or service

---

## 🔴 Phase 4: Explore Feature (TODO)

**Using:** `FEATURE_TEMPLATES.md` for copy-paste templates

### Domain Layer
- [ ] Create entities (use template from FEATURE_TEMPLATES.md)
- [ ] Create abstract repository
- [ ] Create UseCases:
  - [ ] `SearchBooksUseCase`
  - [ ] `GetBookDetailsUseCase`
  - [ ] `FilterBooksUseCase` (optional)

### Data Layer
- [ ] Create models
- [ ] Create `explore_remote_data_source.dart`
- [ ] Create `explore_repository_impl.dart`
- [ ] Generate build files: `flutter pub run build_runner build`

### Presentation Layer
- [ ] Create `explore_event.dart`
- [ ] Create `explore_state.dart`
- [ ] Create `explore_bloc.dart`
- [ ] Update `injection_container.dart` (copy from FEATURE_TEMPLATES.md)
- [ ] Refactor explore screens to use new BLoC
- [ ] Create book details page using BLoC

---

## 🔴 Phase 5: Profile Feature (TODO)

**Using:** `FEATURE_TEMPLATES.md` for copy-paste templates

### Domain Layer
- [ ] `user_profile_entity.dart`
- [ ] `user_listing_entity.dart`
- [ ] Create abstract repository
- [ ] Create UseCases:
  - [ ] `GetUserProfileUseCase`
  - [ ] `UpdateUserProfileUseCase`
  - [ ] `GetUserListingsUseCase`

### Data Layer
- [ ] Create models
- [ ] Create `profile_remote_data_source.dart`
- [ ] Create `profile_repository_impl.dart`
- [ ] Generate build files: `flutter pub run build_runner build`

### Presentation Layer
- [ ] Create `profile_event.dart`
- [ ] Create `profile_state.dart`
- [ ] Create `profile_bloc.dart`
- [ ] Update `injection_container.dart`
- [ ] Refactor profile screens to use new BLoC
- [ ] Create edit profile page
- [ ] Create my listings page

---

## 🔴 Phase 6: Saved Feature (TODO)

**Using:** `FEATURE_TEMPLATES.md` for copy-paste templates

### Domain Layer
- [ ] `saved_book_entity.dart`
- [ ] Create abstract repository
- [ ] Create UseCases:
  - [ ] `GetSavedBooksUseCase`
  - [ ] `RemoveSavedBookUseCase`

### Data Layer
- [ ] Create models
- [ ] Create `saved_remote_data_source.dart`
- [ ] Create `saved_repository_impl.dart`
- [ ] Generate build files: `flutter pub run build_runner build`

### Presentation Layer
- [ ] Create `saved_event.dart`
- [ ] Create `saved_state.dart`
- [ ] Create `saved_bloc.dart`
- [ ] Update `injection_container.dart`
- [ ] Refactor saved items screen to use new BLoC

---

## 🔴 Phase 7: Other Features (TODO)

Consider these features for refactoring:

### Checkout Feature
- [ ] Domain layer with Order and Cart entities
- [ ] Data layer with checkout datasource
- [ ] Presentation layer with checkout BLoC

### Chat Feature
- [ ] Domain layer with Message entity
- [ ] Data layer with Supabase real-time
- [ ] Presentation layer with chat BLoC

### Admin Feature
- [ ] Domain layer with admin-specific entities
- [ ] Data layer with admin datasources
- [ ] Presentation layer with admin BLoCs

### Audiobook Feature
- [ ] Domain layer with audio entities
- [ ] Data layer with audio service
- [ ] Presentation layer with audio BLoC

### PDF Features
- [ ] Consider refactoring to BLoC for consistency
- [ ] Create PDF feature domain/data/presentation

---

## 📝 Phase 8: Update Entry Points

### main.dart
- [ ] Import `injection_container.dart`
- [ ] Call `setupServiceLocator()` before `runApp()`
- [ ] Update app configuration

### navigation.dart/routing
- [ ] Update navigation to use new feature screens
- [ ] Test all routes
- [ ] Verify deep linking still works

### Migrate Old Code
- [ ] Remove old GetX controllers (once replaced with BLoC)
- [ ] Remove old state management code
- [ ] Clean up unused imports

---

## 🧪 Phase 9: Testing

### Unit Tests
- [ ] Test UseCases with MockRespository
- [ ] Test Repositories with MockDataSource
- [ ] Test BLoC with MockUseCase
- [ ] Create `test` folder structure matching `lib`

### Widget Tests
- [ ] Test pages with MockBLoC
- [ ] Test widgets with BLoC providers
- [ ] Test state rendering

### Integration Tests
- [ ] Test feature flows end-to-end
- [ ] Test navigation between features
- [ ] Test error handling

**Commands:**
```bash
flutter test                                    # Run all tests
flutter test test/features/auth/               # Run specific feature tests
flutter test test/ --coverage                  # Generate coverage report
```

---

## 📦 Phase 10: Final Cleanup

### Code Quality
- [ ] Run `flutter analyze`
  ```bash
  flutter analyze
  ```
- [ ] Fix all lint issues
- [ ] Run formatter
  ```bash
  dart format lib/
  ```

### Dependencies
- [ ] Remove unused GetX where possible
- [ ] Keep only necessary dependencies
- [ ] Check pubspec.yaml for conflicts

### Documentation
- [ ] Update README.md with architecture
- [ ] Document custom exceptions/failures
- [ ] Add code comments where needed
- [ ] Update ARCHITECTURE.md (if exists)

### Git
- [ ] Commit by feature: `git commit -m "refactor: implement auth feature with BLoC"`
- [ ] Tag releases: `git tag v2.0.0-bloc-refactor`

---

## 📚 Reference Documents Created

| Document | Purpose |
|----------|---------|
| REFACTORING_SUMMARY.md | Overview of what's done and todo |
| REFACTORING_GUIDE.md | Step-by-step guide for implementing features |
| BLOC_QUICK_REFERENCE.md | Common patterns and code snippets |
| FEATURE_TEMPLATES.md | Ready-to-use templates for copy-paste |
| IMPLEMENTATION_CHECKLIST.md | This file - track progress |

---

## 💾 Useful Commands

```bash
# Setup and generate code
flutter pub get
flutter pub run build_runner build --delete-conflicting-outputs

# Development
flutter run -d emulator-5554
flutter run --debug

# Testing
flutter test
flutter test --coverage

# Code quality
flutter analyze
dart format lib/

# Clean
flutter clean
flutter pub get
```

---

## ⏲️ Estimated Time

| Phase | Complexity | Time |
|-------|-----------|------|
| Setup | Low | 30 min |
| Auth | Medium | 2-3 hours |
| Home | Medium | 2-3 hours |
| Explore | Medium | 2-3 hours |
| Profile | Medium | 2-3 hours |
| Saved | Low | 1-2 hours |
| Other Features | Varies | 5-10 hours |
| Testing | High | 8-12 hours |
| Cleanup | Low | 1-2 hours |
| **TOTAL** | | **30-40 hours** |

**Faster approach:** Do 1-2 features in detail, then follow the same pattern for others.

---

## 🎯 Success Criteria

- [ ] All features follow the same architecture (domain/data/presentation)
- [ ] All state management uses BLoC (no GetX controllers in new code)
- [ ] All BLoCs are properly injected using GetIt
- [ ] All errors are handled with Result<T>
- [ ] All entities use Equatable
- [ ] All tests pass
- [ ] No lint warnings
- [ ] Code is well formatted
- [ ] Navigation works correctly
- [ ] Old code is removed or migrated

---

## 🚀 Next Step

Start with Phase 4 (Explore Feature):
1. Open `FEATURE_TEMPLATES.md`
2. Copy the Explore Feature templates
3. Adapt to your specific needs
4. Follow the 5-step pattern from `REFACTORING_GUIDE.md`
5. Update `injection_container.dart`
6. Run: `flutter pub run build_runner build`
7. Check off on this checklist!

---

**Good luck with your refactoring! 💪**
