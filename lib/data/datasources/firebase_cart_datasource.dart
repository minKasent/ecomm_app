import 'package:cloud_firestore/cloud_firestore.dart';
import '../../core/errors/exceptions.dart';
import '../models/cart_item_model.dart';
import '../models/product_model.dart';

class FirebaseCartDataSource {
  final FirebaseFirestore firestore;

  FirebaseCartDataSource(this.firestore);

  /// Get all cart items for a user
  Future<List<CartItemModel>> getCartItems(String userId) async {
    try {
      final querySnapshot = await firestore
          .collection('cart')
          .where('user_id', isEqualTo: userId)
          .get();

      final List<CartItemModel> cartItems = [];

      for (var doc in querySnapshot.docs) {
        final data = doc.data();
        final productId = data['product_id'] as String;

        // Fetch product details
        final productDoc =
            await firestore.collection('products').doc(productId).get();

        if (productDoc.exists) {
          final productData = productDoc.data()!;
          productData['id'] = productDoc.id; // Add ID to data

          // Create product model
          final product = ProductModel.fromJson(productData);

          // Create cart item with product data
          final cartItem = CartItemModel.fromFirestore(
            data,
            doc.id,
            product,
          );
          cartItems.add(cartItem);
        }
      }

      return cartItems;
    } on FirebaseException catch (e) {
      throw ServerException('Failed to fetch cart items: ${e.message}');
    } catch (e) {
      throw ServerException('Unexpected error fetching cart: $e');
    }
  }

  /// Add product to cart or update quantity if already exists
  Future<void> addToCart(String userId, String productId, int quantity) async {
    try {
      // Check if product already in cart
      final existingCart = await firestore
          .collection('cart')
          .where('user_id', isEqualTo: userId)
          .where('product_id', isEqualTo: productId)
          .get();

      if (existingCart.docs.isNotEmpty) {
        // Update existing cart item
        final doc = existingCart.docs.first;
        final currentQuantity = (doc.data()['quantity'] as num).toInt();
        await doc.reference.update({
          'quantity': currentQuantity + quantity,
        });
      } else {
        // Add new cart item
        await firestore.collection('cart').add({
          'user_id': userId,
          'product_id': productId,
          'quantity': quantity,
          'added_at': FieldValue.serverTimestamp(),
        });
      }
    } on FirebaseException catch (e) {
      throw ServerException('Failed to add to cart: ${e.message}');
    } catch (e) {
      throw ServerException('Unexpected error adding to cart: $e');
    }
  }

  /// Update cart item quantity
  Future<void> updateCartItem(
      String userId, String cartItemId, int quantity) async {
    try {
      if (quantity <= 0) {
        // Remove item if quantity is 0 or negative
        await removeFromCart(userId, cartItemId);
        return;
      }

      await firestore.collection('cart').doc(cartItemId).update({
        'quantity': quantity,
      });
    } on FirebaseException catch (e) {
      throw ServerException('Failed to update cart item: ${e.message}');
    } catch (e) {
      throw ServerException('Unexpected error updating cart: $e');
    }
  }

  /// Remove item from cart
  Future<void> removeFromCart(String userId, String cartItemId) async {
    try {
      await firestore.collection('cart').doc(cartItemId).delete();
    } on FirebaseException catch (e) {
      throw ServerException('Failed to remove from cart: ${e.message}');
    } catch (e) {
      throw ServerException('Unexpected error removing from cart: $e');
    }
  }

  /// Clear all cart items for user
  Future<void> clearCart(String userId) async {
    try {
      final cartItems = await firestore
          .collection('cart')
          .where('user_id', isEqualTo: userId)
          .get();

      final batch = firestore.batch();
      for (var doc in cartItems.docs) {
        batch.delete(doc.reference);
      }

      await batch.commit();
    } on FirebaseException catch (e) {
      throw ServerException('Failed to clear cart: ${e.message}');
    } catch (e) {
      throw ServerException('Unexpected error clearing cart: $e');
    }
  }
}
