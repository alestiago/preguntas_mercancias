// This is a generated file - do not edit.
//
// Generated from repasar/api/services/sessions/v1/types.proto.

// @dart = 3.3

// ignore_for_file: annotate_overrides, camel_case_types, comment_references
// ignore_for_file: constant_identifier_names
// ignore_for_file: curly_braces_in_flow_control_structures
// ignore_for_file: deprecated_member_use_from_same_package, library_prefixes
// ignore_for_file: non_constant_identifier_names, prefer_relative_imports

import 'dart:core' as $core;

import 'package:fixnum/fixnum.dart' as $fixnum;
import 'package:protobuf/protobuf.dart' as $pb;

import 'types.pbenum.dart';

export 'package:protobuf/protobuf.dart' show GeneratedMessageGenericExtensions;

export 'types.pbenum.dart';

class Device extends $pb.GeneratedMessage {
  factory Device({
    $core.String? key,
    $core.String? name,
    DeviceKind? kind,
    $core.String? platform,
  }) {
    final result = Device._();
    if (key != null) result.key = key;
    if (name != null) result.name = name;
    if (kind != null) result.kind = kind;
    if (platform != null) result.platform = platform;
    return result;
  }

  Device._();

  factory Device.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      Device()..mergeFromBuffer(data, registry);
  factory Device.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      Device()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'Device',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'repasar.api.services.sessions.v1'),
      createEmptyInstance: Device.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'key')
    ..aOS(2, _omitFieldNames ? '' : 'name')
    ..aE<DeviceKind>(3, _omitFieldNames ? '' : 'kind',
        enumValues: DeviceKind.values)
    ..aOS(4, _omitFieldNames ? '' : 'platform')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  Device clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  Device copyWith(void Function(Device) updates) =>
      super.copyWith((message) => updates(message as Device)) as Device;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use Device() / Device.new instead')
  static Device create() => Device._();
  static $pb.GeneratedMessage $_createMessage() => Device._();
  @$core.override
  Device createEmptyInstance() => Device._();
  @$core.pragma('dart2js:noInline')
  static Device getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<Device>(Device.$_createMessage);
  static Device? _defaultInstance;

  /// A random UUID persisted per installation or browser profile.
  @$pb.TagNumber(1)
  $core.String get key => $_getSZ(0);
  @$pb.TagNumber(1)
  set key($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasKey() => $_has(0);
  @$pb.TagNumber(1)
  void clearKey() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get name => $_getSZ(1);
  @$pb.TagNumber(2)
  set name($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasName() => $_has(1);
  @$pb.TagNumber(2)
  void clearName() => $_clearField(2);

  @$pb.TagNumber(3)
  DeviceKind get kind => $_getN(2);
  @$pb.TagNumber(3)
  set kind(DeviceKind value) => $_setField(3, value);
  @$pb.TagNumber(3)
  $core.bool hasKind() => $_has(2);
  @$pb.TagNumber(3)
  void clearKind() => $_clearField(3);

  @$pb.TagNumber(4)
  $core.String get platform => $_getSZ(3);
  @$pb.TagNumber(4)
  set platform($core.String value) => $_setString(3, value);
  @$pb.TagNumber(4)
  $core.bool hasPlatform() => $_has(3);
  @$pb.TagNumber(4)
  void clearPlatform() => $_clearField(4);
}

class Session extends $pb.GeneratedMessage {
  factory Session({
    $core.String? uid,
    $core.String? handle,
    $fixnum.Int64? expiresAtMs,
    $core.String? bankId,
  }) {
    final result = Session._();
    if (uid != null) result.uid = uid;
    if (handle != null) result.handle = handle;
    if (expiresAtMs != null) result.expiresAtMs = expiresAtMs;
    if (bankId != null) result.bankId = bankId;
    return result;
  }

  Session._();

  factory Session.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      Session()..mergeFromBuffer(data, registry);
  factory Session.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      Session()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'Session',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'repasar.api.services.sessions.v1'),
      createEmptyInstance: Session.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'uid')
    ..aOS(2, _omitFieldNames ? '' : 'handle')
    ..aInt64(3, _omitFieldNames ? '' : 'expiresAtMs')
    ..aOS(4, _omitFieldNames ? '' : 'bankId')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  Session clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  Session copyWith(void Function(Session) updates) =>
      super.copyWith((message) => updates(message as Session)) as Session;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use Session() / Session.new instead')
  static Session create() => Session._();
  static $pb.GeneratedMessage $_createMessage() => Session._();
  @$core.override
  Session createEmptyInstance() => Session._();
  @$core.pragma('dart2js:noInline')
  static Session getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<Session>(Session.$_createMessage);
  static Session? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get uid => $_getSZ(0);
  @$pb.TagNumber(1)
  set uid($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasUid() => $_has(0);
  @$pb.TagNumber(1)
  void clearUid() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get handle => $_getSZ(1);
  @$pb.TagNumber(2)
  set handle($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasHandle() => $_has(1);
  @$pb.TagNumber(2)
  void clearHandle() => $_clearField(2);

  @$pb.TagNumber(3)
  $fixnum.Int64 get expiresAtMs => $_getI64(2);
  @$pb.TagNumber(3)
  set expiresAtMs($fixnum.Int64 value) => $_setInt64(2, value);
  @$pb.TagNumber(3)
  $core.bool hasExpiresAtMs() => $_has(2);
  @$pb.TagNumber(3)
  void clearExpiresAtMs() => $_clearField(3);

  /// The product the session belongs to. List and Revoke act within it.
  @$pb.TagNumber(4)
  $core.String get bankId => $_getSZ(3);
  @$pb.TagNumber(4)
  set bankId($core.String value) => $_setString(3, value);
  @$pb.TagNumber(4)
  $core.bool hasBankId() => $_has(3);
  @$pb.TagNumber(4)
  void clearBankId() => $_clearField(4);
}

class DeviceHistory extends $pb.GeneratedMessage {
  factory DeviceHistory({
    $core.String? name,
    DeviceKind? kind,
    $core.String? platform,
    $fixnum.Int64? firstSeenAtMs,
    $fixnum.Int64? lastActiveAtMs,
    SessionStatus? status,
    $core.bool? current,
    $core.String? handle,
  }) {
    final result = DeviceHistory._();
    if (name != null) result.name = name;
    if (kind != null) result.kind = kind;
    if (platform != null) result.platform = platform;
    if (firstSeenAtMs != null) result.firstSeenAtMs = firstSeenAtMs;
    if (lastActiveAtMs != null) result.lastActiveAtMs = lastActiveAtMs;
    if (status != null) result.status = status;
    if (current != null) result.current = current;
    if (handle != null) result.handle = handle;
    return result;
  }

  DeviceHistory._();

  factory DeviceHistory.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      DeviceHistory()..mergeFromBuffer(data, registry);
  factory DeviceHistory.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      DeviceHistory()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'DeviceHistory',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'repasar.api.services.sessions.v1'),
      createEmptyInstance: DeviceHistory.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'name')
    ..aE<DeviceKind>(2, _omitFieldNames ? '' : 'kind',
        enumValues: DeviceKind.values)
    ..aOS(3, _omitFieldNames ? '' : 'platform')
    ..aInt64(4, _omitFieldNames ? '' : 'firstSeenAtMs')
    ..aInt64(5, _omitFieldNames ? '' : 'lastActiveAtMs')
    ..aE<SessionStatus>(6, _omitFieldNames ? '' : 'status',
        enumValues: SessionStatus.values)
    ..aOB(7, _omitFieldNames ? '' : 'current')
    ..aOS(8, _omitFieldNames ? '' : 'handle')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  DeviceHistory clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  DeviceHistory copyWith(void Function(DeviceHistory) updates) =>
      super.copyWith((message) => updates(message as DeviceHistory))
          as DeviceHistory;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use DeviceHistory() / DeviceHistory.new instead')
  static DeviceHistory create() => DeviceHistory._();
  static $pb.GeneratedMessage $_createMessage() => DeviceHistory._();
  @$core.override
  DeviceHistory createEmptyInstance() => DeviceHistory._();
  @$core.pragma('dart2js:noInline')
  static DeviceHistory getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<DeviceHistory>(
          DeviceHistory.$_createMessage);
  static DeviceHistory? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get name => $_getSZ(0);
  @$pb.TagNumber(1)
  set name($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasName() => $_has(0);
  @$pb.TagNumber(1)
  void clearName() => $_clearField(1);

  @$pb.TagNumber(2)
  DeviceKind get kind => $_getN(1);
  @$pb.TagNumber(2)
  set kind(DeviceKind value) => $_setField(2, value);
  @$pb.TagNumber(2)
  $core.bool hasKind() => $_has(1);
  @$pb.TagNumber(2)
  void clearKind() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.String get platform => $_getSZ(2);
  @$pb.TagNumber(3)
  set platform($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasPlatform() => $_has(2);
  @$pb.TagNumber(3)
  void clearPlatform() => $_clearField(3);

  @$pb.TagNumber(4)
  $fixnum.Int64 get firstSeenAtMs => $_getI64(3);
  @$pb.TagNumber(4)
  set firstSeenAtMs($fixnum.Int64 value) => $_setInt64(3, value);
  @$pb.TagNumber(4)
  $core.bool hasFirstSeenAtMs() => $_has(3);
  @$pb.TagNumber(4)
  void clearFirstSeenAtMs() => $_clearField(4);

  @$pb.TagNumber(5)
  $fixnum.Int64 get lastActiveAtMs => $_getI64(4);
  @$pb.TagNumber(5)
  set lastActiveAtMs($fixnum.Int64 value) => $_setInt64(4, value);
  @$pb.TagNumber(5)
  $core.bool hasLastActiveAtMs() => $_has(4);
  @$pb.TagNumber(5)
  void clearLastActiveAtMs() => $_clearField(5);

  @$pb.TagNumber(6)
  SessionStatus get status => $_getN(5);
  @$pb.TagNumber(6)
  set status(SessionStatus value) => $_setField(6, value);
  @$pb.TagNumber(6)
  $core.bool hasStatus() => $_has(5);
  @$pb.TagNumber(6)
  void clearStatus() => $_clearField(6);

  @$pb.TagNumber(7)
  $core.bool get current => $_getBF(6);
  @$pb.TagNumber(7)
  set current($core.bool value) => $_setBool(6, value);
  @$pb.TagNumber(7)
  $core.bool hasCurrent() => $_has(6);
  @$pb.TagNumber(7)
  void clearCurrent() => $_clearField(7);

  /// Only present for a live session. Does not authorize requests.
  @$pb.TagNumber(8)
  $core.String get handle => $_getSZ(7);
  @$pb.TagNumber(8)
  set handle($core.String value) => $_setString(7, value);
  @$pb.TagNumber(8)
  $core.bool hasHandle() => $_has(7);
  @$pb.TagNumber(8)
  void clearHandle() => $_clearField(8);
}

class Replacement extends $pb.GeneratedMessage {
  factory Replacement({
    $core.String? label,
    $fixnum.Int64? lastActiveAtMs,
    $core.String? challenge,
  }) {
    final result = Replacement._();
    if (label != null) result.label = label;
    if (lastActiveAtMs != null) result.lastActiveAtMs = lastActiveAtMs;
    if (challenge != null) result.challenge = challenge;
    return result;
  }

  Replacement._();

  factory Replacement.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      Replacement()..mergeFromBuffer(data, registry);
  factory Replacement.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      Replacement()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'Replacement',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'repasar.api.services.sessions.v1'),
      createEmptyInstance: Replacement.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'label')
    ..aInt64(2, _omitFieldNames ? '' : 'lastActiveAtMs')
    ..aOS(3, _omitFieldNames ? '' : 'challenge')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  Replacement clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  Replacement copyWith(void Function(Replacement) updates) =>
      super.copyWith((message) => updates(message as Replacement))
          as Replacement;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use Replacement() / Replacement.new instead')
  static Replacement create() => Replacement._();
  static $pb.GeneratedMessage $_createMessage() => Replacement._();
  @$core.override
  Replacement createEmptyInstance() => Replacement._();
  @$core.pragma('dart2js:noInline')
  static Replacement getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<Replacement>(
          Replacement.$_createMessage);
  static Replacement? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get label => $_getSZ(0);
  @$pb.TagNumber(1)
  set label($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasLabel() => $_has(0);
  @$pb.TagNumber(1)
  void clearLabel() => $_clearField(1);

  @$pb.TagNumber(2)
  $fixnum.Int64 get lastActiveAtMs => $_getI64(1);
  @$pb.TagNumber(2)
  set lastActiveAtMs($fixnum.Int64 value) => $_setInt64(1, value);
  @$pb.TagNumber(2)
  $core.bool hasLastActiveAtMs() => $_has(1);
  @$pb.TagNumber(2)
  void clearLastActiveAtMs() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.String get challenge => $_getSZ(2);
  @$pb.TagNumber(3)
  set challenge($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasChallenge() => $_has(2);
  @$pb.TagNumber(3)
  void clearChallenge() => $_clearField(3);
}

class SessionLimit extends $pb.GeneratedMessage {
  factory SessionLimit({
    $core.Iterable<Replacement>? choices,
  }) {
    final result = SessionLimit._();
    if (choices != null) result.choices.addAll(choices);
    return result;
  }

  SessionLimit._();

  factory SessionLimit.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SessionLimit()..mergeFromBuffer(data, registry);
  factory SessionLimit.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SessionLimit()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'SessionLimit',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'repasar.api.services.sessions.v1'),
      createEmptyInstance: SessionLimit.$_createMessage)
    ..pPM<Replacement>(1, _omitFieldNames ? '' : 'choices',
        subBuilder: Replacement.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SessionLimit clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SessionLimit copyWith(void Function(SessionLimit) updates) =>
      super.copyWith((message) => updates(message as SessionLimit))
          as SessionLimit;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use SessionLimit() / SessionLimit.new instead')
  static SessionLimit create() => SessionLimit._();
  static $pb.GeneratedMessage $_createMessage() => SessionLimit._();
  @$core.override
  SessionLimit createEmptyInstance() => SessionLimit._();
  @$core.pragma('dart2js:noInline')
  static SessionLimit getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<SessionLimit>(
          SessionLimit.$_createMessage);
  static SessionLimit? _defaultInstance;

  @$pb.TagNumber(1)
  $pb.PbList<Replacement> get choices => $_getList(0);
}

const $core.bool _omitFieldNames =
    $core.bool.fromEnvironment('protobuf.omit_field_names');
const $core.bool _omitMessageNames =
    $core.bool.fromEnvironment('protobuf.omit_message_names');
