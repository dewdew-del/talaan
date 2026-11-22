/// An open borrow item older than this is overdue (spec §6.3; configurable later).
const overdueAfter = Duration(hours: 24);

/// The requested items the admin's phone already shows as out (warn, don't block).
Set<String> itemsAlreadyOut(List<String> itemIds, Set<String> outIds) =>
    itemIds.where(outIds.contains).toSet();

bool isOverdue(DateTime handedOverAt, DateTime now) =>
    now.difference(handedOverAt) > overdueAfter;
