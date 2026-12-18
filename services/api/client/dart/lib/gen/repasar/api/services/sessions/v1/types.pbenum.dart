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

import 'package:protobuf/protobuf.dart' as $pb;

class DeviceKind extends $pb.ProtobufEnum {
  static const DeviceKind DEVICE_KIND_UNSPECIFIED =
      DeviceKind._(0, _omitEnumNames ? '' : 'DEVICE_KIND_UNSPECIFIED');
  static const DeviceKind DEVICE_KIND_PHONE =
      DeviceKind._(1, _omitEnumNames ? '' : 'DEVICE_KIND_PHONE');
  static const DeviceKind DEVICE_KIND_TABLET =
      DeviceKind._(2, _omitEnumNames ? '' : 'DEVICE_KIND_TABLET');
  static const DeviceKind DEVICE_KIND_LAPTOP =
      DeviceKind._(3, _omitEnumNames ? '' : 'DEVICE_KIND_LAPTOP');
  static const DeviceKind DEVICE_KIND_DESKTOP =
      DeviceKind._(4, _omitEnumNames ? '' : 'DEVICE_KIND_DESKTOP');

  static const $core.List<DeviceKind> values = <DeviceKind>[
    DEVICE_KIND_UNSPECIFIED,
    DEVICE_KIND_PHONE,
    DEVICE_KIND_TABLET,
    DEVICE_KIND_LAPTOP,
    DEVICE_KIND_DESKTOP,
  ];

  static final $core.List<DeviceKind?> _byValue =
      $pb.ProtobufEnum.$_initByValueList(values, 4);
  static DeviceKind? valueOf($core.int value) =>
      value < 0 || value >= _byValue.length ? null : _byValue[value];

  const DeviceKind._(super.value, super.name);
}

class SessionStatus extends $pb.ProtobufEnum {
  static const SessionStatus SESSION_STATUS_UNSPECIFIED =
      SessionStatus._(0, _omitEnumNames ? '' : 'SESSION_STATUS_UNSPECIFIED');
  static const SessionStatus SESSION_STATUS_ACTIVE =
      SessionStatus._(1, _omitEnumNames ? '' : 'SESSION_STATUS_ACTIVE');
  static const SessionStatus SESSION_STATUS_CLOSED =
      SessionStatus._(2, _omitEnumNames ? '' : 'SESSION_STATUS_CLOSED');
  static const SessionStatus SESSION_STATUS_REVOKED =
      SessionStatus._(3, _omitEnumNames ? '' : 'SESSION_STATUS_REVOKED');
  static const SessionStatus SESSION_STATUS_EXPIRED =
      SessionStatus._(4, _omitEnumNames ? '' : 'SESSION_STATUS_EXPIRED');

  static const $core.List<SessionStatus> values = <SessionStatus>[
    SESSION_STATUS_UNSPECIFIED,
    SESSION_STATUS_ACTIVE,
    SESSION_STATUS_CLOSED,
    SESSION_STATUS_REVOKED,
    SESSION_STATUS_EXPIRED,
  ];

  static final $core.List<SessionStatus?> _byValue =
      $pb.ProtobufEnum.$_initByValueList(values, 4);
  static SessionStatus? valueOf($core.int value) =>
      value < 0 || value >= _byValue.length ? null : _byValue[value];

  const SessionStatus._(super.value, super.name);
}

const $core.bool _omitEnumNames =
    $core.bool.fromEnvironment('protobuf.omit_enum_names');
