//
//  Generated code. Do not modify.
//  source: repasar/api/services/sessions/v1/service.proto
//

import "package:connectrpc/connect.dart" as connect;

import "open.pb.dart" as repasarapiservicessessionsv1open;
import "service.connect.spec.dart" as specs;
import "replace.pb.dart" as repasarapiservicessessionsv1replace;
import "current.pb.dart" as repasarapiservicessessionsv1current;
import "list.pb.dart" as repasarapiservicessessionsv1list;
import "revoke.pb.dart" as repasarapiservicessessionsv1revoke;
import "record_activity.pb.dart" as repasarapiservicessessionsv1record_activity;

extension type SessionsServiceClient(connect.Transport _transport) {
  Future<repasarapiservicessessionsv1open.OpenResponse> open(
    repasarapiservicessessionsv1open.OpenRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.SessionsService.open,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  Future<repasarapiservicessessionsv1replace.ReplaceResponse> replace(
    repasarapiservicessessionsv1replace.ReplaceRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.SessionsService.replace,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  Future<repasarapiservicessessionsv1current.CurrentResponse> current(
    repasarapiservicessessionsv1current.CurrentRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.SessionsService.current,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  Future<repasarapiservicessessionsv1list.ListResponse> list(
    repasarapiservicessessionsv1list.ListRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.SessionsService.list,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  Future<repasarapiservicessessionsv1revoke.RevokeResponse> revoke(
    repasarapiservicessessionsv1revoke.RevokeRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.SessionsService.revoke,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  Future<repasarapiservicessessionsv1record_activity.RecordActivityResponse>
  recordActivity(
    repasarapiservicessessionsv1record_activity.RecordActivityRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.SessionsService.recordActivity,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }
}
