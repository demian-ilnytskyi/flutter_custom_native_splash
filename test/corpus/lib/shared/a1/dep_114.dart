import 'package:equatable/equatable.dart';
import 'package:formz/formz.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';

export 'empty_stub.dart';

part 'empty_stub.dart';
part 'empty_stub.dart';
part 'empty_stub.dart';
part 'empty_stub.dart';

class IndustryPageState extends Equatable with IndustryPageStateMixin {
  const IndustryPageState({
    this.status = FormzSubmissionStatus.initial,
    this.hasCachedEvents = false,
    this.cachedCategory,
    this.eventsResponse = const IndustryEventsResponse(),
    this.transfers = const [],
    this.skiHire = const [],
    this.liftPasses = const [],
    this.skiLessons = const [],
    this.expandedSections = const {},
    this.errorMessage = '',
    this.validEvents = const [],
    this.validSkiHire = const [],
    this.validLiftPasses = const [],
    this.validSkiLessons = const [],
    this.groupedEvents = const {},
    this.hasMapMarkers = false,
    this.showPaymentStatus = false,
    List<IndustryEventListEntry>? eventListEntries,
    List<IndustryEventDayGroupEntry>? dayGroupEntries,
    EventDayGroupSplit? dayGroupsSplit,
    ItemSplit<IndustryEventTicket>? ticketsSplit,
    List<IndustryDayGroupEntry<IndustryTransferItem>>? transferDayGroupEntries,
    DayGroupSplit<IndustryTransferItem>? transfersDayGroupsSplit,
    List<IndustryDayGroupEntry<IndustrySkiHireItem>>? skiHireDayGroupEntries,
    DayGroupSplit<IndustrySkiHireItem>? skiHireDayGroupsSplit,
    List<IndustryDayGroupEntry<IndustryLiftPassItem>>?
        liftPassesDayGroupEntries,
    DayGroupSplit<IndustryLiftPassItem>? liftPassesDayGroupsSplit,
    List<IndustryDayGroupEntry<IndustrySkiLessonItem>>?
        skiLessonsDayGroupEntries,
    DayGroupSplit<IndustrySkiLessonItem>? skiLessonsDayGroupsSplit,
  })  : _eventListEntries = eventListEntries,
        _dayGroupEntries = dayGroupEntries,
        _dayGroupsSplit = dayGroupsSplit,
        _ticketsSplit = ticketsSplit,
        _transferDayGroupEntries = transferDayGroupEntries,
        _transfersDayGroupsSplit = transfersDayGroupsSplit,
        _skiHireDayGroupEntries = skiHireDayGroupEntries,
        _skiHireDayGroupsSplit = skiHireDayGroupsSplit,
        _liftPassesDayGroupEntries = liftPassesDayGroupEntries,
        _liftPassesDayGroupsSplit = liftPassesDayGroupsSplit,
        _skiLessonsDayGroupEntries = skiLessonsDayGroupEntries,
        _skiLessonsDayGroupsSplit = skiLessonsDayGroupsSplit;

  factory IndustryPageState.fromData({
    FormzSubmissionStatus status = FormzSubmissionStatus.initial,
    bool hasCachedEvents = false,
    IndustryPriorityCategory? cachedCategory,
    IndustryEventsResponse eventsResponse = const IndustryEventsResponse(),
    List<IndustryTransferItem> transfers = const [],
    List<IndustrySkiHireItem> skiHire = const [],
    List<IndustryLiftPassItem> liftPasses = const [],
    List<IndustrySkiLessonItem> skiLessons = const [],
    Set<IndustrySectionType> expandedSections = const {},
    String errorMessage = '',
    bool showPaymentStatus = false,
  }) =>
      IndustryPageStateHelpers.fromData(
        status: status,
        hasCachedEvents: hasCachedEvents,
        cachedCategory: cachedCategory,
        eventsResponse: eventsResponse,
        transfers: transfers,
        skiHire: skiHire,
        liftPasses: liftPasses,
        skiLessons: skiLessons,
        expandedSections: expandedSections,
        errorMessage: errorMessage,
        showPaymentStatus: showPaymentStatus,
      );

  // Static helpers preserved for callers
  static List<IndustryEventDayGroupEntry> buildDayGroupEntries(
          List<IndustryEventItem> events) =>
      _IndustryGroupingHelper.buildDayGroupEntries(events);
  static EventDayGroupSplit splitDayGroupsByEventLimit(
    List<IndustryEventDayGroupEntry> groups, {
    int maxEvents = 4,
  }) =>
      _IndustryGroupingHelper.splitDayGroupsByEventLimit(groups,
          maxEvents: maxEvents);

  final FormzSubmissionStatus status;
  @override
  final bool hasCachedEvents;
  @override
  final IndustryPriorityCategory? cachedCategory;
  @override
  final IndustryEventsResponse eventsResponse;
  @override
  final List<IndustryTransferItem> transfers;
  @override
  final List<IndustrySkiHireItem> skiHire;
  @override
  final List<IndustryLiftPassItem> liftPasses;
  @override
  final List<IndustrySkiLessonItem> skiLessons;
  final String errorMessage;
  final List<IndustryEventItem> validEvents;
  final List<IndustrySkiHireItem> validSkiHire;
  final List<IndustryLiftPassItem> validLiftPasses;
  final List<IndustrySkiLessonItem> validSkiLessons;
  final Map<String, List<IndustryEventItem>> groupedEvents;
  final bool hasMapMarkers;
  final bool showPaymentStatus;
  @override
  final Set<IndustrySectionType> expandedSections;

  @override
  final List<IndustryEventListEntry>? _eventListEntries;
  @override
  final List<IndustryEventDayGroupEntry>? _dayGroupEntries;
  @override
  final EventDayGroupSplit? _dayGroupsSplit;
  @override
  final ItemSplit<IndustryEventTicket>? _ticketsSplit;
  @override
  final List<IndustryDayGroupEntry<IndustryTransferItem>>?
      _transferDayGroupEntries;
  @override
  final DayGroupSplit<IndustryTransferItem>? _transfersDayGroupsSplit;
  @override
  final List<IndustryDayGroupEntry<IndustrySkiHireItem>>?
      _skiHireDayGroupEntries;
  @override
  final DayGroupSplit<IndustrySkiHireItem>? _skiHireDayGroupsSplit;
  @override
  final List<IndustryDayGroupEntry<IndustryLiftPassItem>>?
      _liftPassesDayGroupEntries;
  @override
  final DayGroupSplit<IndustryLiftPassItem>? _liftPassesDayGroupsSplit;
  @override
  final List<IndustryDayGroupEntry<IndustrySkiLessonItem>>?
      _skiLessonsDayGroupEntries;
  @override
  final DayGroupSplit<IndustrySkiLessonItem>? _skiLessonsDayGroupsSplit;

  @override
  List<Object?> get props => [
        status,
        hasCachedEvents,
        cachedCategory,
        eventsResponse,
        transfers,
        skiHire,
        liftPasses,
        skiLessons,
        expandedSections,
        errorMessage,
        validEvents,
        validSkiHire,
        validLiftPasses,
        validSkiLessons,
        groupedEvents,
        hasMapMarkers,
        showPaymentStatus,
        _eventListEntries,
        _dayGroupEntries,
        _dayGroupsSplit,
        _ticketsSplit,
        _transferDayGroupEntries,
        _transfersDayGroupsSplit,
        _skiHireDayGroupEntries,
        _skiHireDayGroupsSplit,
        _liftPassesDayGroupEntries,
        _liftPassesDayGroupsSplit,
        _skiLessonsDayGroupEntries,
        _skiLessonsDayGroupsSplit,
      ];
}
