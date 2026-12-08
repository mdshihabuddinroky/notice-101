// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'notice_view.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$NoticeView {

 NoticeFilter get filter; Set<String> get expanded; Set<String> get held;
/// Create a copy of NoticeView
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$NoticeViewCopyWith<NoticeView> get copyWith => _$NoticeViewCopyWithImpl<NoticeView>(this as NoticeView, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as NoticeView;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is NoticeView&&(identical(other.filter, _this.filter) || other.filter == _this.filter)&&const DeepCollectionEquality().equals(other.expanded, _this.expanded)&&const DeepCollectionEquality().equals(other.held, _this.held));
}


@override
int get hashCode {
  final _this = this as NoticeView;
  return Object.hash(runtimeType,_this.filter,const DeepCollectionEquality().hash(_this.expanded),const DeepCollectionEquality().hash(_this.held));
}

@override
String toString() {
  final _this = this as NoticeView;
  return 'NoticeView(filter: ${_this.filter}, expanded: ${_this.expanded}, held: ${_this.held})';
}


}

/// @nodoc
abstract mixin class $NoticeViewCopyWith<$Res>  {
  factory $NoticeViewCopyWith(NoticeView value, $Res Function(NoticeView) _then) = _$NoticeViewCopyWithImpl;
@useResult
$Res call({
 NoticeFilter filter, Set<String> expanded, Set<String> held
});




}
/// @nodoc
class _$NoticeViewCopyWithImpl<$Res>
    implements $NoticeViewCopyWith<$Res> {
  _$NoticeViewCopyWithImpl(this._self, this._then);

  final NoticeView _self;
  final $Res Function(NoticeView) _then;

/// Create a copy of NoticeView
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? filter = null,Object? expanded = null,Object? held = null,}) {
  return _then(NoticeView(
filter: null == filter ? _self.filter : filter // ignore: cast_nullable_to_non_nullable
as NoticeFilter,expanded: null == expanded ? _self.expanded : expanded // ignore: cast_nullable_to_non_nullable
as Set<String>,held: null == held ? _self.held : held // ignore: cast_nullable_to_non_nullable
as Set<String>,
  ));
}

}


/// Adds pattern-matching-related methods to [NoticeView].
extension NoticeViewPatterns on NoticeView {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _NoticeView value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _NoticeView() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _NoticeView value)  $default,){
final _that = this;
switch (_that) {
case _NoticeView():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _NoticeView value)?  $default,){
final _that = this;
switch (_that) {
case _NoticeView() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( NoticeFilter filter,  Set<String> expanded,  Set<String> held)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _NoticeView() when $default != null:
return $default(_that.filter,_that.expanded,_that.held);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( NoticeFilter filter,  Set<String> expanded,  Set<String> held)  $default,) {final _that = this;
switch (_that) {
case _NoticeView():
return $default(_that.filter,_that.expanded,_that.held);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( NoticeFilter filter,  Set<String> expanded,  Set<String> held)?  $default,) {final _that = this;
switch (_that) {
case _NoticeView() when $default != null:
return $default(_that.filter,_that.expanded,_that.held);case _:
  return null;

}
}

}

/// @nodoc


class _NoticeView implements NoticeView {
  const _NoticeView({this.filter = NoticeFilter.all,  Set<String> expanded = const <String>{},  Set<String> held = const <String>{}}): _expanded = expanded,_held = held;
  

@override@JsonKey() final  NoticeFilter filter;
 final  Set<String> _expanded;
@override@JsonKey() Set<String> get expanded {
  if (_expanded is EqualUnmodifiableSetView) return _expanded;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableSetView(_expanded);
}

 final  Set<String> _held;
@override@JsonKey() Set<String> get held {
  if (_held is EqualUnmodifiableSetView) return _held;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableSetView(_held);
}


/// Create a copy of NoticeView
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$NoticeViewCopyWith<_NoticeView> get copyWith => __$NoticeViewCopyWithImpl<_NoticeView>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _NoticeView&&(identical(other.filter, filter) || other.filter == filter)&&const DeepCollectionEquality().equals(other.expanded, _expanded)&&const DeepCollectionEquality().equals(other.held, _held));
}


@override
int get hashCode {
    return Object.hash(runtimeType,filter,const DeepCollectionEquality().hash(_expanded),const DeepCollectionEquality().hash(_held));
}

@override
String toString() {
    return 'NoticeView(filter: $filter, expanded: $expanded, held: $held)';
}


}

/// @nodoc
abstract mixin class _$NoticeViewCopyWith<$Res> implements $NoticeViewCopyWith<$Res> {
  factory _$NoticeViewCopyWith(_NoticeView value, $Res Function(_NoticeView) _then) = __$NoticeViewCopyWithImpl;
@override @useResult
$Res call({
 NoticeFilter filter, Set<String> expanded, Set<String> held
});




}
/// @nodoc
class __$NoticeViewCopyWithImpl<$Res>
    implements _$NoticeViewCopyWith<$Res> {
  __$NoticeViewCopyWithImpl(this._self, this._then);

  final _NoticeView _self;
  final $Res Function(_NoticeView) _then;

/// Create a copy of NoticeView
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? filter = null,Object? expanded = null,Object? held = null,}) {
  return _then(_NoticeView(
filter: null == filter ? _self.filter : filter // ignore: cast_nullable_to_non_nullable
as NoticeFilter,expanded: null == expanded ? _self._expanded : expanded // ignore: cast_nullable_to_non_nullable
as Set<String>,held: null == held ? _self._held : held // ignore: cast_nullable_to_non_nullable
as Set<String>,
  ));
}


}

// dart format on
