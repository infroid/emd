import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';

import '../app/words.dart';

/// Every part of the app with a page of its own, in the order for somebody who has not opened one yet: what most people need most often
/// first. Home and the search show them, `uses.dart` counts them.
enum Feature {
  medicines('rx', Obj.pillbottle),
  doctors('doctors', Obj.stethoscope),
  health('track', Obj.heartmonitor, adults: true),
  visits('appointments', Obj.calendar),
  addRecord('upload', Obj.camera),
  checkIn('abhaScan', Obj.scan),
  bodyMap('anatomy', Obj.mannequin),
  records('ehr', Obj.records),
  pharmacy('pharmacy', Obj.shop),
  reminders('reminders', Obj.clock),
  todo('todo', Obj.tick, adults: true),
  emergency('sos', Obj.ambulance),
  week('weekly', Obj.clipboard, adults: true),
  brief('brief', Obj.sunrise, adults: true),
  mealPlan('dietSheet', Obj.calorie),
  research('research', Obj.report, adults: true),
  medicalId('medical', Obj.idcard),
  contacts('contacts', Obj.phone),
  family('family', Obj.people),
  myDoctor('pcpPicker', Obj.doctor),
  abha('abhaHub', Obj.abha),
  insurance('insurance', Obj.insurance),
  clinicCode('code', Obj.prescription),
  whoSaw('accessLog', Obj.seen),
  privacy('privacy', Obj.lock),
  thisPhone('onPhone', Obj.mobile),
  language('language', Obj.letter),
  help('helpCenter', Obj.info);

  const Feature(this.page, this.obj, {this.adults = false});

  /// The name of its page.
  final String page;
  final Obj obj;

  /// Its page only tells a child that it is for adults.
  final bool adults;

  static final _byPage = {for (final f in values) f.page: f};
  static Feature? of(String page) => _byPage[page];

  String name(AppWords w) => switch (this) {
    medicines => w.medicinesTitle,
    doctors => w.tabDoctors,
    health => w.homeHealth,
    visits => w.visitsAppointments,
    addRecord => w.recordsAdd,
    checkIn => w.visitsCheckIn,
    bodyMap => w.homeBodyMap,
    records => w.tabRecords,
    pharmacy => w.pharmacyTitle,
    reminders => w.remindersTitle,
    todo => w.trackTodo,
    emergency => w.emergencyTitle,
    week => w.trackWeek,
    brief => w.briefTitle,
    mealPlan => w.homeMealPlan,
    research => w.researchTitle,
    medicalId => w.profileMedicalId,
    contacts => w.emergencyContactsTitle,
    family => w.familyTitle,
    myDoctor => w.doctorsMain,
    abha => w.profileAbha,
    insurance => w.insuranceTitle,
    clinicCode => w.visitsClinicCode,
    whoSaw => w.homeWhoSaw,
    privacy => w.privacyTitle,
    thisPhone => w.profileThisPhone,
    language => w.profileLanguage,
    help => w.helpTitle,
  };

  /// Other words that people look for it with.
  String also(AppWords w) => switch (this) {
    visits => w.homeAlsoVisits,
    pharmacy => w.homeAlsoPharmacy,
    reminders => w.homeAlsoReminders,
    addRecord => w.homeAlsoAdd,
    emergency => 'SOS',
    insurance => w.homeAlsoInsurance,
    privacy => w.homeAlsoPrivacy,
    _ => '',
  };
}

extension OpenFeature on BuildContext {
  /// A place of the bottom bar opens as from there: nothing lies below it.
  void openFeature(Feature f) => EmdRoutes.of(this).byName[f.page]?.tab == null ? open(f.page) : start(f.page);
}
