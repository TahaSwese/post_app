import 'package:bloc/bloc.dart';
import 'package:meta/meta.dart';

part 'post_more_state.dart';

class PostMoreCubit extends Cubit<PostMoreState> {
  PostMoreCubit() : super(PostMoreInitial());
}
