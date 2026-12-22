import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'home_repository.dart';

class HomeState extends Equatable {
  final bool isLoading;
  final HomeDashboardData? data;

  const HomeState({this.isLoading = false, this.data});

  HomeState copyWith({bool? isLoading, HomeDashboardData? data}) {
    return HomeState(
      isLoading: isLoading ?? this.isLoading,
      data: data ?? this.data,
    );
  }

  @override
  List<Object?> get props => [isLoading, data];
}

class HomeBloc extends Cubit<HomeState> {
  HomeBloc(this._repository) : super(const HomeState(isLoading: true));

  final HomeRepository _repository;

  Future<void> loadHome() async {
    emit(state.copyWith(isLoading: true));
    final dashboard = await _repository.getHomeDashboard();
    emit(state.copyWith(isLoading: false, data: dashboard));
  }
}
