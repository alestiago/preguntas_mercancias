import 'package:flutter/material.dart' as material;
import 'package:flutter/widgets.dart';

import '../banner/app_banner.dart';
import '../button/app_button.dart';
import '../check_list/app_check_list.dart';
import '../choice_tile/app_choice_tile.dart';
import '../confirm_dialog/app_confirm_dialog.dart';
import '../content_frame/app_content_frame.dart';
import '../continue_with_email_button/app_continue_with_email_button.dart';
import '../continue_with_google_button/app_continue_with_google_button.dart';
import '../empty_slot/app_empty_slot.dart';
import '../field_button/app_field_button.dart';
import '../internal/material_theme.dart';
import '../list_row/app_list_row.dart';
import '../list_section/app_list_section.dart';
import '../loading_indicator/app_loading_indicator.dart';
import '../annotated_text/app_annotated_text.dart';
import '../message_panel/app_message_panel.dart';
import '../number_stepper/app_number_stepper.dart';
import '../outcome_layout/app_outcome_layout.dart';
import '../page_header/app_page_header.dart';
import '../pill/app_pill.dart';
import '../progress_bar/app_progress_bar.dart';
import '../radio_mark/app_radio_mark.dart';
import '../search_layout/app_search_layout.dart';
import '../segmented_control/app_segmented_control.dart';
import '../sheet/app_sheet.dart';
import '../slot_meter/app_slot_meter.dart';
import '../stat/app_stat.dart';
import '../status_badge/app_status_badge.dart';
import '../step_indicator/app_step_indicator.dart';
import '../step_list/app_step_list.dart';
import '../step_marker/app_step_marker.dart';
import '../surface/app_surface.dart';
import '../switch/app_switch.dart';
import '../table/app_table.dart';
import '../text_field/app_text_field.dart';
import '../top_bar/app_top_bar.dart';
import 'ui_kit_colors.dart';
import 'ui_kit_typography.dart';

/// Provides a brand's look to every component below it.
class UiKitTheme extends StatelessWidget {
  const UiKitTheme({super.key, required this.data, required this.child});

  final UiKitThemeData data;
  final Widget child;

  static UiKitThemeData of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<_UiKitScope>();
    if (scope == null) {
      throw FlutterError(
        'No UiKitTheme found. Wrap the widget in a UiKitTheme or a UiKitApp.',
      );
    }
    return scope.data;
  }

  @override
  Widget build(BuildContext context) {
    return _UiKitScope(
      data: data,
      child: material.Theme(data: materialThemeFor(data), child: child),
    );
  }
}

class _UiKitScope extends InheritedWidget {
  const _UiKitScope({required this.data, required super.child});

  final UiKitThemeData data;

  @override
  bool updateShouldNotify(_UiKitScope oldWidget) => data != oldWidget.data;
}

/// A brand's colors and type, and the component styles that differ from the
/// defaults.
///
/// A component's own `style` wins over these styles, and these win over the
/// defaults derived from [colors].
@immutable
class UiKitThemeData {
  const UiKitThemeData({
    required this.colors,
    this.typography = const UiKitTypography.standard(),
    this.bannerStyle,
    this.buttonStyle,
    this.checkListStyle,
    this.choiceTileStyle,
    this.confirmDialogStyle,
    this.contentFrameStyle,
    this.continueWithEmailButtonStyle,
    this.continueWithGoogleButtonStyle,
    this.emptySlotStyle,
    this.fieldButtonStyle,
    this.listRowStyle,
    this.listSectionStyle,
    this.loadingIndicatorStyle,
    this.annotatedTextStyle,
    this.messagePanelStyle,
    this.numberStepperStyle,
    this.outcomeLayoutStyle,
    this.pageHeaderStyle,
    this.pillStyle,
    this.progressBarStyle,
    this.radioMarkStyle,
    this.searchLayoutStyle,
    this.segmentedControlStyle,
    this.sheetStyle,
    this.slotMeterStyle,
    this.statStyle,
    this.statusBadgeStyle,
    this.stepIndicatorStyle,
    this.stepListStyle,
    this.stepMarkerStyle,
    this.surfaceStyle,
    this.switchStyle,
    this.tableStyle,
    this.textFieldStyle,
    this.topBarStyle,
  });

  final UiKitColors colors;
  final UiKitTypography typography;
  final AppBannerStyle? bannerStyle;
  final AppButtonStyle? buttonStyle;
  final AppCheckListStyle? checkListStyle;
  final AppChoiceTileStyle? choiceTileStyle;
  final AppConfirmDialogStyle? confirmDialogStyle;
  final AppContentFrameStyle? contentFrameStyle;
  final AppContinueWithEmailButtonStyle? continueWithEmailButtonStyle;
  final AppContinueWithGoogleButtonStyle? continueWithGoogleButtonStyle;
  final AppEmptySlotStyle? emptySlotStyle;
  final AppFieldButtonStyle? fieldButtonStyle;
  final AppListRowStyle? listRowStyle;
  final AppListSectionStyle? listSectionStyle;
  final AppLoadingIndicatorStyle? loadingIndicatorStyle;
  final AppAnnotatedTextStyle? annotatedTextStyle;
  final AppMessagePanelStyle? messagePanelStyle;
  final AppNumberStepperStyle? numberStepperStyle;
  final AppOutcomeLayoutStyle? outcomeLayoutStyle;
  final AppPageHeaderStyle? pageHeaderStyle;
  final AppPillStyle? pillStyle;
  final AppProgressBarStyle? progressBarStyle;
  final AppRadioMarkStyle? radioMarkStyle;
  final AppSearchLayoutStyle? searchLayoutStyle;
  final AppSegmentedControlStyle? segmentedControlStyle;
  final AppSheetStyle? sheetStyle;
  final AppSlotMeterStyle? slotMeterStyle;
  final AppStatStyle? statStyle;
  final AppStatusBadgeStyle? statusBadgeStyle;
  final AppStepIndicatorStyle? stepIndicatorStyle;
  final AppStepListStyle? stepListStyle;
  final AppStepMarkerStyle? stepMarkerStyle;
  final AppSurfaceStyle? surfaceStyle;
  final AppSwitchStyle? switchStyle;
  final AppTableStyle? tableStyle;
  final AppTextFieldStyle? textFieldStyle;
  final AppTopBarStyle? topBarStyle;
}
