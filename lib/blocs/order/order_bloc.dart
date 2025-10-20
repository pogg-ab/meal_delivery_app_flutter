// lib/blocs/order/order_bloc.dart (FINAL FIX)

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:http/http.dart' as http;
import 'package:logger/logger.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';

import '../../models/order_model.dart';
import 'order_event.dart';
import 'order_state.dart';

class OrderBloc extends Bloc<OrderEvent, OrderState> {
  final _logger = Logger(printer: PrettyPrinter(methodCount: 1));
  final String _baseUrl = "http://72.60.90.233:8001";

  OrderBloc() : super(OrdersInitial()) {
    on<FetchOrders>(_onFetchOrders);
    on<CancelOrder>(_onCancelOrder);
  }

  Future<void> _onCancelOrder(
    CancelOrder event,
    Emitter<OrderState> emit,
  ) async {
    _logger.i("--- BLoC: Attempting to Cancel Order: ${event.orderId} ---");

    try {
      final prefs = await SharedPreferences.getInstance();
      final accessToken = prefs.getString('accessToken');

      if (accessToken == null) {
        _logger.e("Auth Error: Access token is null.");
        emit(OrderCancellationFailure(message: "Authentication error. Please log in again."));
        return;
      }

      // --- THE ONLY CHANGE IS ON THIS LINE: http.patch -> http.post ---
      final response = await http.post(
        Uri.parse("$_baseUrl/orders/${event.orderId}/cancel"),
        headers: {
          'Content-Type': 'application/json; charset=UTF-8',
          'Authorization': 'Bearer $accessToken',
        },
        body: jsonEncode({}), // The body is still needed
      );

      _logger.i("POST /cancel Response Status: ${response.statusCode}"); // Updated log
      _logger.d("POST /cancel Response Body: ${response.body}"); // Updated log

      if (response.statusCode == 200 || response.statusCode == 201) {
        _logger.i("✅ Successfully cancelled order ${event.orderId}");
        emit(OrderCancellationSuccess());
        add(FetchOrders());
      } else {
        _logger.e("API Error during cancellation. Response: ${response.body}");
        final errorBody = jsonDecode(response.body);
        final errorMessage = errorBody['message'] ?? 'Failed to cancel order.';
        emit(OrderCancellationFailure(message: errorMessage));
      }
    } catch (e, stackTrace) {
      _logger.e(
        "FATAL: Exception during order cancellation",
        error: e,
        stackTrace: stackTrace,
      );
      emit(OrderCancellationFailure(message: e.toString()));
    }
  }

  Future<void> _onFetchOrders(
    FetchOrders event,
    Emitter<OrderState> emit,
  ) async {
    if (state is! OrdersLoaded) {
      emit(OrdersLoading());
    }
    _logger.i("--- BLoC: Fetching User Orders ---");

    try {
      final prefs = await SharedPreferences.getInstance();
      final accessToken = prefs.getString('accessToken');

      if (accessToken == null) {
        throw Exception("User not authenticated.");
      }

      final response = await http.get(
        Uri.parse("$_baseUrl/orders"),
        headers: {'Authorization': 'Bearer $accessToken'},
      );
      
      _logger.d("GET /orders Raw Response Body:\n${response.body}");

      if (response.statusCode == 200) {
        final List<dynamic> ordersJson = jsonDecode(response.body);
        final List<OrderModel> orders = ordersJson.map((json) => OrderModel.fromJson(json)).toList();
        orders.sort((a, b) => b.createdAt.compareTo(a.createdAt));
        emit(OrdersLoaded(orders: orders));
      } else {
        throw Exception('Failed to load orders. Server responded with Status Code: ${response.statusCode}');
      }
    } catch (e, stackTrace) {
      _logger.e("Error fetching orders", error: e, stackTrace: stackTrace);
      emit(OrdersError(message: e.toString()));
    }
  }
}