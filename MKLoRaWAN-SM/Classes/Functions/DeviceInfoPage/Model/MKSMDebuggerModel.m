//
//  MKSMDebuggerModel.m
//  MKLoRaWAN-SM
//

#import "MKSMDebuggerModel.h"

#import "MKLoRaLogDatabaseManager.h"
#import "MKSMCentralManager.h"

@interface MKSMDebuggerModel ()<mk_sm_centralManagerLogDelegate>

@property (nonatomic, copy)void (^logBlock)(NSString *log);

@end

@implementation MKSMDebuggerModel

#pragma mark - MKLoRaDebuggerPageProtocol
- (void)fetchLogDataWithSucBlock:(void (^)(NSArray<NSDictionary *> * _Nonnull))sucBlock
                     failedBlock:(void (^)(NSError * _Nonnull))failedBlock {
    [MKLoRaLogDatabaseManager readLocalLogsWithMacAddress:self.macAddress
                                            databaseName:@"MKSMLogDB"
                                               tableName:@"MKSMLogDataTable"
                                                sucBlock:sucBlock
                                             failedBlock:failedBlock];
}

- (void)deleteAllLogsWithSucBlock:(void (^)(void))sucBlock
                      failedBlock:(void (^)(NSError * _Nonnull))failedBlock {
    [MKLoRaLogDatabaseManager deleteDatasWithMacAddress:self.macAddress
                                           databaseName:@"MKSMLogDB"
                                              tableName:@"MKSMLogDataTable"
                                               sucBlock:sucBlock
                                            failedBlock:failedBlock];
}

- (void)insertLogDatas:(NSArray<NSDictionary *> *)logList
            macAddress:(NSString *)macAddress
             sucBlock:(void (^)(void))sucBlock
          failedBlock:(void (^)(NSError * _Nonnull))failedBlock {
    [MKLoRaLogDatabaseManager insertLogDatas:logList
                                 macAddress:macAddress
                               databaseName:@"MKSMLogDB"
                                  tableName:@"MKSMLogDataTable"
                                   sucBlock:sucBlock
                                failedBlock:failedBlock];
}

- (void)startDebuggerModeWithLogBlock:(void (^)(NSString * _Nonnull))logBlock {
    self.logBlock = logBlock;
    [MKSMCentralManager shared].logDelegate = self;
    [[MKSMCentralManager shared] notifyLogData:YES];
}

- (void)stopDebuggerMode {
    self.logBlock = nil;
    [[MKSMCentralManager shared] notifyLogData:NO];
}

#pragma mark - mk_sm_centralManagerLogDelegate
- (void)mk_sm_receiveLog:(NSString *)deviceLog {
    if (!self.logBlock || deviceLog.length == 0) {
        return;
    }
    self.logBlock(deviceLog);
}

- (BOOL)isDeviceConnected {
    return ([MKSMCentralManager shared].connectStatus == mk_sm_centralConnectStatusConnected);
}

#pragma mark - MKLoRaDebuggerPageProtocol optional
- (NSString *)debuggerModeStartNotificationName {
    return @"mk_sm_startDebuggerMode";
}

- (NSString *)debuggerModeStopNotificationName {
    return @"mk_sm_stopDebuggerMode";
}

- (NSString *)popToRootViewControllerNotificationName {
    return @"mk_sm_popToRootViewControllerNotification";
}

- (NSString *)peripheralConnectStateChangedNotificationName {
    return mk_sm_peripheralConnectStateChangedNotification;
}

@end
