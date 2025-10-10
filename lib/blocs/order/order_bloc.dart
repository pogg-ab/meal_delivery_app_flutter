// lib/blocs/order/order_bloc.dart (with Logger)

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

  OrderBloc() : super(OrdersInitial()) {
    on<FetchOrders>(_onFetchOrders);
  }

  Future<void> _onFetchOrders(
    FetchOrders event,
    Emitter<OrderState> emit,
  ) async {
    emit(OrdersLoading());
    _logger.i("--- Fetching User Orders ---");

    try {
      final prefs = await SharedPreferences.getInstance();
      final accessToken = prefs.getString('accessToken');

      if (accessToken == null) {
        _logger.e("Auth Error: Access token is null. Cannot fetch orders.");
        throw Exception("User not authenticated. Please log in again.");
      }

      _logger.d("Using Access Token: $accessToken");

      final response = await http.get(
        Uri.parse("http://72.60.90.233:8001/orders"),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $accessToken',
        },
      );

      _logger.i("GET /orders Response Status Code: ${response.statusCode}");
      _logger.d("GET /orders Response Body: ${response.body}");

      if (response.statusCode == 200) {
        final List<dynamic> ordersJson = jsonDecode(response.body);
        final List<OrderModel> orders = ordersJson
            .map((json) => OrderModel.fromJson(json))
            .toList();

        orders.sort((a, b) => b.createdAt.compareTo(a.createdAt));

        _logger.i("✅ Successfully fetched and parsed ${orders.length} orders.");
        emit(OrdersLoaded(orders: orders));
      } else {
        _logger.e(
          "API Error: Failed to load orders. Server returned non-200 status.",
        );
        throw Exception(
          'Failed to load orders (Status Code: ${response.statusCode})',
        );
      }
    } catch (e, stackTrace) {
      _logger.e(
        "FATAL: An exception occurred in OrderBloc",
        error: e,
        stackTrace: stackTrace,
      );
      emit(OrdersError(message: e.toString()));
    }
  }
}
