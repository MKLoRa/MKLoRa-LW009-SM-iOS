#pragma mark ****************************************Enumerate************************************************

#pragma mark - MKSMCentralManager

typedef NS_ENUM(NSInteger, mk_sm_centralConnectStatus) {
    mk_sm_centralConnectStatusUnknow,                                           //未知状态
    mk_sm_centralConnectStatusConnecting,                                       //正在连接
    mk_sm_centralConnectStatusConnected,                                        //连接成功
    mk_sm_centralConnectStatusConnectedFailed,                                  //连接失败
    mk_sm_centralConnectStatusDisconnect,
};

typedef NS_ENUM(NSInteger, mk_sm_centralManagerStatus) {
    mk_sm_centralManagerStatusUnable,                           //不可用
    mk_sm_centralManagerStatusEnable,                           //可用状态
};

typedef NS_ENUM(NSInteger, mk_sm_filterRelationship) {
    mk_sm_filterRelationship_null,
    mk_sm_filterRelationship_mac,
    mk_sm_filterRelationship_advName,
    mk_sm_filterRelationship_rawData,
    mk_sm_filterRelationship_advNameAndRawData,
    mk_sm_filterRelationship_macAndadvNameAndRawData,
    mk_sm_filterRelationship_advNameOrRawData,
};

typedef NS_ENUM(NSInteger, mk_sm_filterByTLMVersion) {
    mk_sm_filterByTLMVersion_null,             //Do not filter data.
    mk_sm_filterByTLMVersion_0,                //Unencrypted TLM data.
    mk_sm_filterByTLMVersion_1,                //Encrypted TLM data.
};

typedef NS_ENUM(NSInteger, mk_sm_filterByOther) {
    mk_sm_filterByOther_A,                 //Filter by A condition.
    mk_sm_filterByOther_AB,                //Filter by A & B condition.
    mk_sm_filterByOther_AOrB,              //Filter by A | B condition.
    mk_sm_filterByOther_ABC,               //Filter by A & B & C condition.
    mk_sm_filterByOther_ABOrC,             //Filter by (A & B) | C condition.
    mk_sm_filterByOther_AOrBOrC,           //Filter by A | B | C condition.
};




typedef NS_ENUM(NSInteger, mk_sm_parkDetectionAlogorithms) {
    mk_sm_parkDetectionAlogorithms_magneticSensor,                     //Magnetic Sensor Only 
    mk_sm_parkDetectionAlogorithms_radar,                              //Radar Only
    mk_sm_parkDetectionAlogorithms_jointDetection,                     //Joint Detection(Magnetic&Radar)
};

typedef NS_ENUM(NSInteger, mk_sm_loraWanRegion) {
    mk_sm_loraWanRegionAS923,
    mk_sm_loraWanRegionAU915,
    mk_sm_loraWanRegionCN470,
    mk_sm_loraWanRegionCN779,
    mk_sm_loraWanRegionEU433,
    mk_sm_loraWanRegionEU868,
    mk_sm_loraWanRegionKR920,
    mk_sm_loraWanRegionIN865,
    mk_sm_loraWanRegionUS915,
    mk_sm_loraWanRegionRU864,
    mk_sm_loraWanRegionAS923_1,
    mk_sm_loraWanRegionAS923_2,
    mk_sm_loraWanRegionAS923_3,
    mk_sm_loraWanRegionAS923_4,
};

typedef NS_ENUM(NSInteger, mk_sm_loraWanModem) {
    mk_sm_loraWanModemABP,
    mk_sm_loraWanModemOTAA,
};

typedef NS_ENUM(NSInteger, mk_sm_loraWanMessageType) {
    mk_sm_loraWanUnconfirmMessage,          //Non-acknowledgement frame.
    mk_sm_loraWanConfirmMessage,            //Confirm the frame.
};

typedef NS_ENUM(NSInteger, mk_sm_txPower) {
    mk_sm_txPowerNeg40dBm,   //RadioTxPower:-40dBm
    mk_sm_txPowerNeg20dBm,   //-20dBm
    mk_sm_txPowerNeg16dBm,   //-16dBm
    mk_sm_txPowerNeg12dBm,   //-12dBm
    mk_sm_txPowerNeg8dBm,    //-8dBm
    mk_sm_txPowerNeg4dBm,    //-4dBm
    mk_sm_txPower0dBm,       //0dBm
    mk_sm_txPower3dBm,       //3dBm
    mk_sm_txPower4dBm,       //4dBm
};

typedef NS_ENUM(NSInteger, mk_sm_detectionStatus) {
    mk_sm_detectionStatus_noMotionDetected,
    mk_sm_detectionStatus_motionDetected,
    mk_sm_detectionStatus_all
};

typedef NS_ENUM(NSInteger, mk_sm_sensorSensitivity) {
    mk_sm_sensorSensitivity_low,
    mk_sm_sensorSensitivity_medium,
    mk_sm_sensorSensitivity_high,
    mk_sm_sensorSensitivity_all
};

typedef NS_ENUM(NSInteger, mk_sm_doorStatus) {
    mk_sm_doorStatus_close,
    mk_sm_doorStatus_open,
    mk_sm_doorStatus_all
};

typedef NS_ENUM(NSInteger, mk_sm_delayResponseStatus) {
    mk_sm_delayResponseStatus_low,
    mk_sm_delayResponseStatus_medium,
    mk_sm_delayResponseStatus_high,
    mk_sm_delayResponseStatus_all
};

@protocol mk_sm_BLEFilterRawDataProtocol <NSObject>

/// The currently filtered data type, refer to the definition of different Bluetooth data types by the International Bluetooth Organization, 1 byte of hexadecimal data
@property (nonatomic, copy)NSString *dataType;

/// Data location to start filtering.
@property (nonatomic, assign)NSInteger minIndex;

/// Data location to end filtering.
@property (nonatomic, assign)NSInteger maxIndex;

/// The currently filtered content. If minIndex==0,maxIndex must be 0.The data length should be maxIndex-minIndex, if maxIndex=0&&minIndex==0, the item length is not checked whether it meets the requirements.MAX length:29 Bytes
@property (nonatomic, copy)NSString *rawData;

@end

#pragma mark ****************************************Delegate************************************************

@protocol mk_sm_centralManagerScanDelegate <NSObject>

/// Scan to new device.
/// @param deviceModel device
/*
 @{
 @"rssi":@(-55),
 @"peripheral":peripheral,
 @"deviceName":@"LW008-MT",
 
 @"deviceType":@"00",           //@"00":LR1110  @"10":L76
 @"txPower":@(-55),             //dBm
 @"deviceState":@"0",           //0 (Standby Mode), 1 (Timing Mode), 2 (Periodic Mode), 3 (Motion Mode)
 @"lowPower":@(lowPower),       //Whether the device is in a low battery state.
 @"needPassword":@(YES),
 @"idle":@(NO),               //Whether the device is idle.
 @"move":@(YES),               //Whether there is any movement from the last lora payload to the current broadcast moment (for example, 0 means no movement, 1 means movement).
 @"voltage":@"3.333",           //V
 @"macAddress":@"AA:BB:CC:DD:EE:FF",
 @"connectable":advDic[CBAdvertisementDataIsConnectable],
 }
 */
- (void)mk_sm_receiveDevice:(NSDictionary *)deviceModel;

@optional

/// Starts scanning equipment.
- (void)mk_sm_startScan;

/// Stops scanning equipment.
- (void)mk_sm_stopScan;

@end


@protocol mk_sm_centralManagerLogDelegate <NSObject>

- (void)mk_sm_receiveLog:(NSString *)deviceLog;

@end
