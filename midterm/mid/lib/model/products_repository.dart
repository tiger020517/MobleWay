// Copyright 2018-present the Flutter authors. All Rights Reserved.
//
// Licensed under the Apache License, Version 2.0 (the "License");
// you may not use this file except in compliance with the License.
// You may obtain a copy of the License at
//
// http://www.apache.org/licenses/LICENSE-2.0
//
// Unless required by applicable law or agreed to in writing, software
// distributed under the License is distributed on an "AS IS" BASIS,
// WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
// See the License for the specific language governing permissions and
// limitations under the License.

import 'product.dart';

// lib/model/products_repository.dart

// ...
class ProductsRepository {
  static const List<Product> _allProducts = [
    Product(
      category: Category.home,
      id: 0, 
      name: 'Vagabond sack',
      price: 120,
      assetName: 'assets/hotel1.png', 
      stars: 4,
      location: 'Gangnam, Seoul',
    ),
    
    Product(
      category: Category.home,
      id: 1,
      name: 'Nae Jip',
      price: 150,
      assetName: 'assets/hotel2.png',
      stars: 5,
      location: 'Jongno, Seoul',
    ),
    Product(
      category: Category.home,
      id: 2,
      name: 'Gabin yee jip',
      price: 200,
      assetName: 'assets/hotel3.png',
      stars: 3,
      location: 'Myeongdong, Seoul',
    ),
    Product(
      category: Category.home,
      id: 3,
      name: 'jihoon yee jip',
      price: 250,
      assetName: 'assets/hotel4.png',
      stars: 4,
      location: 'Hongdae, Seoul',
    ),
    Product(
      category: Category.home,
      id: 4,
      name: 'cream yee jip',
      price: 300,
      assetName: 'assets/hotel5.png',
      stars: 5,
      location: 'Itaewon, Seoul',
    ),
    Product(
      category: Category.home,
      id: 5,
      name: 'Mola',
      price: 180,
      assetName: 'assets/hotel6.png',
      stars: 4,
      location: 'Jamsil, Seoul',
    ),
  ];

    static List<Product> loadProducts(Category category) {
    if (category == Category.all) {
      return _allProducts;
    } else {
      return _allProducts.where((p) => p.category == category).toList();
    }
  }
}