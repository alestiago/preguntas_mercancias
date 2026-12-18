//
//  Generated code. Do not modify.
//  source: repasar/api/services/sessions/v1/service.proto
//

import "package:connectrpc/connect.dart" as connect;

import "open.pb.dart" as repasarapiservicessessionsv1open;
import "replace.pb.dart" as repasarapiservicessessionsv1replace;
import "current.pb.dart" as repasarapiservicessessionsv1current;
import "list.pb.dart" as repasarapiservicessessionsv1list;
import "revoke.pb.dart" as repasarapiservicessessionsv1revoke;
import "record_activity.pb.dart" as repasarapiservicessessionsv1record_activity;

abstract final class SessionsService {
  /// Fully-qualified name of the SessionsService service.
  static const name = 'repasar.api.services.sessions.v1.SessionsService';

  static const open = connect.Spec(
    '/$name/Open',
    connect.StreamType.unary,
    repasarapiservicessessionsv1open.OpenRequest.new,
    repasarapiservicessessionsv1open.OpenResponse.new,
  );

  static const replace = connect.Spec(
    '/$name/Replace',
    connect.StreamType.unary,
    repasarapiservicessessionsv1replace.ReplaceRequest.new,
    repasarapiservicessessionsv1replace.ReplaceResponse.new,
  );

  static const current = connect.Spec(
    '/$name/Current',
    connect.StreamType.unary,
    repasarapiservicessessionsv1current.CurrentRequest.new,
    repasarapiservicessessionsv1current.CurrentResponse.new,
  );

  static const list = connect.Spec(
    '/$name/List',
    connect.StreamType.unary,
    repasarapiservicessessionsv1list.ListRequest.new,
    repasarapiservicessessionsv1list.ListResponse.new,
  );

  static const revoke = connect.Spec(
    '/$name/Revoke',
    connect.StreamType.unary,
    repasarapiservicessessionsv1revoke.RevokeRequest.new,
    repasarapiservicessessionsv1revoke.RevokeResponse.new,
  );

  static const recordActivity = connect.Spec(
    '/$name/RecordActivity',
    connect.StreamType.unary,
    repasarapiservicessessionsv1record_activity.RecordActivityRequest.new,
    repasarapiservicessessionsv1record_activity.RecordActivityResponse.new,
  );
}
