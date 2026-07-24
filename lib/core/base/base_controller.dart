import 'package:flutter/material.dart';

/// Represents UI view states for presentation handling.
enum ViewState { initial, loading, success, error, empty }

/// Base Controller class providing reactive state management and error handling.
abstract class BaseController extends ChangeNotifier {
  ViewState _state = ViewState.initial;
  String? _errorMessage;

  ViewState get state => _state;
  String? get errorMessage => _errorMessage;

  bool get isLoading => _state == ViewState.loading;
  bool get hasError => _state == ViewState.error;
  bool get isEmpty => _state == ViewState.empty;
  bool get isSuccess => _state == ViewState.success;

  void setState(ViewState newState, {String? errorMessage}) {
    _state = newState;
    _errorMessage = errorMessage;
    notifyListeners();
  }

  void setLoading() => setState(ViewState.loading);
  void setSuccess() => setState(ViewState.success);
  void setEmpty() => setState(ViewState.empty);
  void setError(String message) => setState(ViewState.error, errorMessage: message);
}
