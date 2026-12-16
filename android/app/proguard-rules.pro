# Extra R8 rules for release builds.
#
# play-services-ads pulls in WorkManager 2.7.0 and Room 2.2.5, whose bundled
# rules keep these classes but not their constructors. R8 full mode (the AGP
# default) then strips the no-argument constructors that WorkManager and Room
# call by reflection, and the app crashed at launch with
# "Failed to create an instance of androidx.work.impl.WorkDatabase".
-keep class * extends androidx.room.RoomDatabase {
    <init>();
}
-keep class * extends androidx.work.InputMerger {
    public <init>();
}
