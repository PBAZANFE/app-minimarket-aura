# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project Overview

Flutter mobile application for a minimarket "Minimarket Aura" (coursework - UCV ACTIVIDAD-S7). Multi-screen app with login, product browsing, catalog, and coupons.

## Build & Test Commands

```bash
# Analyze code for errors
flutter analyze

# Run tests
flutter test

# Run a specific test file
flutter test test/widget_test.dart
```

## Tech Stack

- **Flutter 3.44+** (channel stable) with Dart 3.12+
- **Material 3** design with green color scheme (`#059669`)
- No external dependencies beyond `flutter/material.dart` and `cupertino_icons`
- Data loaded from local JSON asset file

## Project Structure

```
lib/
  main.dart                    # App entry point + MinimarketApp theme
  pantalla_login.dart          # Login screen (credentials: admin/123456)
  pantalla_principal.dart      # Main hub with tabs: Home, Catalog, Coupons, Profile
  pantalla_catalogo.dart       # Product catalog with category filter, search, and sort
  pantalla_cupones.dart        # Coupons/promotions screen
  modelos/
    producto.dart              # Producto data model (fromJson)
  servicios/
    carga_productos.dart       # JSON loader service with cache
assets/
  data/
    productos.json             # Central product database (23 products)
test/
  widget_test.dart             # Basic smoke test
```

## Architecture

- **MinimarketApp** - Root `MaterialApp` with Material 3 theme (green `#059669`)
- **PantallaLogin** - Login screen with Form + GlobalKey validations (admin/123456)
- **PantallaPrincipal** - Main screen with IndexedStack tabs:
  - Tab 0: Home (offer carousel, category shortcuts, featured products)
  - Tab 1: Catalog (PantallaCatalogo) with category selector, search bar, sort menu
  - Tab 2: Coupons (PantallaCupones) with offer cards and discount list
  - Tab 3: Profile (placeholder)
- State management: `StatefulWidget` with `setState`
- Navigation: `IndexedStack` for tabs, `Navigator.pushReplacement` for login
- Data: Products loaded from `assets/data/productos.json` via `CargaProductos` service

## App Features

- Login validation (empty fields, min length, error messages with icons)
- Auto-sliding offer carousel (3 banners, 6s interval, manual swipe enabled)
- 10 categories matching catalog (navigates to catalog on tap)
- Product catalog with category chips, search by name, sort by name/price
- "Ver todos" navigates to catalog showing all products
- Featured products grid (filtered by `destacado: true` in JSON)
- Coupons screen with header curve, ticket-style cards, filter chips
- Responsive product grids (2/3 columns on home, 2/4 columns on catalog)
- All product images hosted on Cloudinary

## Data Model

Products in `productos.json` have: `nombre`, `precio` (S/ format), `categoria`, `imagen` (Cloudinary URL), `color` (hex), `destacado` (boolean). Categories are derived dynamically from the JSON data.
