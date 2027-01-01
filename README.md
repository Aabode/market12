# 🛒 Classified Marketplace App

A modern cross-platform Flutter marketplace application that enables users to buy, sell, and discover products and services across multiple categories. Designed with scalability and flexibility in mind, the application supports everything from vehicles and real estate to jobs, electronics, services, and commercial showrooms through a clean, responsive, and feature-rich user experience.

The project demonstrates advanced Flutter UI development, dynamic category management, reusable component architecture, interactive maps, real-time communication, and responsive layouts suitable for large-scale marketplace platforms.

---

## 🌐 Live Demo

🔗 **Web Demo:** https://classified-marketplace-demo.web.app/

---

## 📸 Screenshots

<img width="5692" height="6800" alt="classified marketplace mockup" src="https://github.com/user-attachments/assets/c3db125f-50b4-45bd-be74-cd8d4d743a49" />

---

## ✨ Features

### 🛍️ Marketplace Platform

* Multi-category marketplace
* Dynamic category hierarchy
* Product browsing and discovery
* Advanced search functionality
* Favorite listings
* Featured advertisements
* Advertisement reporting and visible moderation status
* Privacy policy and confirmed account deletion flows

### 🚗 Category Support

* Vehicles & Automotive
* Real Estate
* Electronics
* Jobs
* Services
* Livestock & Pets
* Kids & Toys
* Number Plates
* Commercial Showrooms

### 📝 Smart Ad Posting

* Multi-step listing creation
* Dynamic forms based on category
* Multiple image uploads
* Province/city preference selector (user preference only)
* Custom listing attributes
* Contact visibility settings

### 📍 Search & Filtering

* Province/city preference selection (not advertisement location filtering)
* Category filtering
* Brand filtering
* Transaction type filters
* Price filtering
* Regional city selection

### 💬 Communication

* In-app messaging
* WhatsApp integration
* Direct phone calling
* SMS launcher
* Seller profile pages

### 📊 Seller Dashboard

* My Ads management
* Listing analytics
* View statistics
* Advertisement performance
* Edit and delete listings
* Promotional listing support

---

## 🛠️ Tech Stack

* **Framework:** Flutter
* **Language:** Dart
* **Architecture:** feature modules with GetX controllers, typed models, and repository/data services
* **State Management:** GetX
* **Backend:** Supabase (PostgreSQL, Auth, private Storage, and Realtime)
* **Networking:** supabase_flutter
* **Maps:** Google Maps Flutter
* **Local Storage:** SharedPreferences for UI preferences; flutter_secure_storage 11.x for auth sessions and PKCE (Android API 24+, backup disabled)
* **Communication:** url_launcher

The province/city selector keeps the existing location schema (`provinces.id`
text and `cities.id` bigint identity). It does not seed cities or add
advertisement location persistence/filtering without a separate schema decision
and an explicit product request.

See [the Supabase backend guide](supabase/README.md) for migrations, client configuration, security, and Realtime lifecycle notes.

---

## 📂 Project Structure

```text
lib/
├── bindings/                 # GetX route dependencies
├── controllers/              # screen state and use-case coordination
├── core/                     # errors, async states, presentation helpers
├── data/                     # repositories and reference data
├── localization/             # translations and localization delegates
├── models/                   # typed API/domain models
├── modules/                  # feature screens (Home, My Ads, Notifications)
├── routes/                   # named routes and route names
├── services/                 # Supabase/Auth/Storage/Realtime services
├── theme/                    # colors, spacing, and themes
├── widgets/                  # reusable typed feature widgets
├── views/                    # legacy screens/widgets and compatibility exports
└── main.dart
```

`main.dart` registers shared services and GetMaterialApp uses `AppRoutes.pages`.
Home, My Ads, and Notifications controllers own loading, error, refresh, and
stale-response state; Supabase calls stay in repositories/services. Old
`controller`, `repositories`, `services/marketplace_repository.dart`, `utils`,
and `views` import paths remain as compatibility exports where needed.

---

## 📱 Main Modules

* User Authentication
* Marketplace Home
* Category Browser
* Product Details
* Smart Ad Posting
* Interactive Maps
* Chat & Messaging
* Commercial Showrooms
* User Profile
* Seller Dashboard
* Favorites
* Search & Filters

---

## 🚀 Getting Started

### Prerequisites

* Flutter SDK
* Android Studio or VS Code
* Android Emulator / iOS Simulator / Physical Device

### Installation

```bash
git clone https://github.com/abdulsaboor009/classified-marketplace-demo.git

cd classified-marketplace-demo

flutter pub get

flutter run \
  --dart-define=SUPABASE_URL=https://your-project.supabase.co \
  --dart-define=SUPABASE_ANON_KEY=your-publishable-or-anon-key
```

The anon/publishable key is client-safe; never supply a service-role key. The
onboarding and profile screens provide Supabase sign-in, registration, recovery,
and live own-profile editing. Home reads approved advertisements through the
search RPC; My Ads and Notifications require a signed-in user and support
refresh. Private images use owner-namespace Storage paths, and local/offline
caching is restricted to public categories and approved public searches with
raw search text hashed. See [the Supabase backend guide](supabase/README.md) for
PKCE redirect setup, migrations, and security requirements.

---

## 🎨 UI/UX Highlights

* Modern marketplace-inspired interface
* Responsive Flutter layouts
* Reusable UI components
* Smooth page transitions
* Rich filtering experience
* Interactive Google Maps integration
* Optimized product browsing
* Clean and scalable design system

---

## ⚠️ Challenges Faced

### Dynamic Category Architecture

Designing a flexible marketplace capable of supporting multiple categories with completely different data structures while maintaining a reusable and scalable codebase.

### Smart Listing Builder

Building a dynamic ad creation system where input fields automatically change based on the selected category, reducing duplication and improving maintainability.

### Communication Integration

Implementing seamless communication features including WhatsApp, phone calls, SMS, and in-app messaging while providing a smooth user experience across platforms.

### Performance Optimization

Optimizing large product feeds containing numerous images, maps, and rich content to ensure smooth scrolling and responsive interactions.

---

## 📚 What I Learned

This project strengthened my knowledge of:

* Large-scale Flutter application architecture
* Dynamic form generation
* REST API integration
* Google Maps integration
* State management using GetX
* Reusable widget architecture
* Marketplace application workflows
* Performance optimization techniques
* Responsive mobile UI development

---

## 🔮 Future Improvements

* Real-time push notifications
* Payment gateway integration
* Live bidding system
* AI-powered product recommendations
* Dark mode
* Multi-language support
* Advanced seller analytics
* Cloud synchronization

---

## 👨‍💻 Author

**Abdul Saboor**

Flutter Developer

* 💼 LinkedIn: https://www.linkedin.com/in/absaboorktk/
* 🌐 Portfolio: https://absaboorktk.wixsite.com/flutter-developer

---

## 📄 Note

This repository contains a portfolio demonstration of a classified marketplace application. Some features and business logic have been simplified or modified for demonstration purposes while preserving the application's overall architecture, workflows, and user experience.
