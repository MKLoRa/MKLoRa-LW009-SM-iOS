//
//  MKSMFilterByRawDataModel.m
//  MKLoRaWAN-SM_Example
//
//  Created by aa on 2024/6/7.
//  Copyright © 2024 aadyx2007@163.com. All rights reserved.
//

#import "MKSMFilterByRawDataModel.h"

#import "MKMacroDefines.h"
#import "MKBaseTableView.h"

#import "MKSMInterface.h"
#import "MKSMInterface+MKSMConfig.h"

#import "MKFilterByBeaconController.h"
#import "MKFilterByBXPButtonController.h"
#import "MKFilterByBXPTagController.h"
#import "MKFilterByOtherController.h"
#import "MKFilterByPirController.h"
#import "MKFilterByTLMController.h"
#import "MKFilterByUIDController.h"
#import "MKFilterByURLController.h"

#import "MKSMFilterByBeaconModel.h"
#import "MKSMFilterByBXPButtonModel.h"
#import "MKSMFilterByBXPTagModel.h"
#import "MKSMFilterByOtherModel.h"
#import "MKSMFilterByPirModel.h"
#import "MKSMFilterByTLMModel.h"
#import "MKSMFilterByUIDModel.h"
#import "MKSMFilterByURLModel.h"

@interface MKSMFilterByRawDataModel ()

@property (nonatomic, strong)dispatch_queue_t readQueue;

@property (nonatomic, strong)dispatch_semaphore_t semaphore;

@end

@implementation MKSMFilterByRawDataModel

@synthesize pageTitle = _pageTitle;
@synthesize iBeacon = _iBeacon;
@synthesize uid = _uid;
@synthesize url = _url;
@synthesize tlm = _tlm;
@synthesize bxpBeacon = _bxpBeacon;
@synthesize bxpDeviceInfo = _bxpDeviceInfo;
@synthesize bxpAcc = _bxpAcc;
@synthesize bxpTH = _bxpTH;
@synthesize bxpButton = _bxpButton;
@synthesize bxpTag = _bxpTag;
@synthesize other = _other;
@synthesize pir = _pir;
@synthesize tof = _tof;
@synthesize nanoBeacon = _nanoBeacon;

- (instancetype)init {
    self = [super init];
    if (self) {
        _pageTitle = @"Filter by Raw Data";
        // SM 硬件不支持 TOF / NanoBeacon 原始数据过滤，保持 NO
        _tof = NO;
        _nanoBeacon = NO;
    }
    return self;
}

#pragma mark - MKFilterByRawDataProtocol

- (NSArray<NSNumber *> *)supportedRawDataTypesForSection2 {
    return @[@(mk_filterByRawDataType_BXPButton),
             @(mk_filterByRawDataType_BXPTag),
             @(mk_filterByRawDataType_PIR),
             @(mk_filterByRawDataType_Other)];
}

- (void)pushFilterControllerForRawType:(mk_filterByRawDataType)rawType
                          navController:(UINavigationController *)navController {
    switch (rawType) {
        case mk_filterByRawDataType_BXPButton: {
            MKFilterByBXPButtonController *vc = [[MKFilterByBXPButtonController alloc] init];
            MKSMFilterByBXPButtonModel *model = [[MKSMFilterByBXPButtonModel alloc] init];
            model.pageTitle = @"BXP-Button Filter";
            vc.protocol = (id<MKFilterByBXPButtonProtocol>)model;
            [navController pushViewController:vc animated:YES];
            break;
        }
        case mk_filterByRawDataType_BXPTag: {
            MKFilterByBXPTagController *vc = [[MKFilterByBXPTagController alloc] init];
            MKSMFilterByBXPTagModel *model = [[MKSMFilterByBXPTagModel alloc] init];
            model.pageTitle = @"BXP-T&S";
            vc.protocol = (id<MKFilterByBXPTagProtocol>)model;
            [navController pushViewController:vc animated:YES];
            break;
        }
        case mk_filterByRawDataType_PIR: {
            MKFilterByPirController *vc = [[MKFilterByPirController alloc] init];
            MKSMFilterByPirModel *model = [[MKSMFilterByPirModel alloc] init];
            model.pageTitle = @"MK-PIR Filter";
            vc.protocol = (id<MKFilterByPirProtocol>)model;
            [navController pushViewController:vc animated:YES];
            break;
        }
        case mk_filterByRawDataType_Other: {
            MKFilterByOtherController *vc = [[MKFilterByOtherController alloc] init];
            MKSMFilterByOtherModel *model = [[MKSMFilterByOtherModel alloc] init];
            model.pageTitle = @"Other Type Filter";
            vc.protocol = (id<MKFilterByOtherProtocol>)model;
            [navController pushViewController:vc animated:YES];
            break;
        }
        default:
            break;
    }
}

- (void)configBXPDeviceInfoStatus:(BOOL)isOn
                         sucBlock:(void (^)(void))sucBlock
                      failedBlock:(void (^)(NSError *error))failedBlock {
    [MKSMInterface sm_configFilterByBXPDeviceInfoStatus:isOn sucBlock:^{
        self.bxpDeviceInfo = isOn;
        if (sucBlock) sucBlock();
    } failedBlock:^(NSError * _Nonnull error) {
        if (failedBlock) failedBlock(error);
    }];
}

- (void)configBXPAccStatus:(BOOL)isOn
                  sucBlock:(void (^)(void))sucBlock
               failedBlock:(void (^)(NSError *error))failedBlock {
    [MKSMInterface sm_configBXPAccFilterStatus:isOn sucBlock:^{
        self.bxpAcc = isOn;
        if (sucBlock) sucBlock();
    } failedBlock:^(NSError * _Nonnull error) {
        if (failedBlock) failedBlock(error);
    }];
}

- (void)configBXPTHStatus:(BOOL)isOn
                 sucBlock:(void (^)(void))sucBlock
              failedBlock:(void (^)(NSError *error))failedBlock {
    [MKSMInterface sm_configBXPTHFilterStatus:isOn sucBlock:^{
        self.bxpTH = isOn;
        if (sucBlock) sucBlock();
    } failedBlock:^(NSError * _Nonnull error) {
        if (failedBlock) failedBlock(error);
    }];
}

#pragma mark - 读写设备

- (void)readDataWithSucBlock:(void (^)(void))sucBlock failedBlock:(void (^)(NSError *error))failedBlock {
    dispatch_async(self.readQueue, ^{
        if (![self readFilterByRawDataStatus]) {
            [self operationFailedBlockWithMsg:@"Read Data Error" block:failedBlock];
            return;
        }
        moko_dispatch_main_safe(^{
            if (sucBlock) {
                sucBlock();
            }
        });
    });
}

#pragma mark - interface

- (BOOL)readFilterByRawDataStatus {
    __block BOOL success = NO;
    [MKSMInterface sm_readFilterTypeStatusWithSucBlock:^(id  _Nonnull returnData) {
        success = YES;
        self.iBeacon = [returnData[@"result"][@"iBeacon"] boolValue];
        self.uid = [returnData[@"result"][@"uid"] boolValue];
        self.url = [returnData[@"result"][@"url"] boolValue];
        self.tlm = [returnData[@"result"][@"tlm"] boolValue];
        self.bxpBeacon = [returnData[@"result"][@"bxp_beacon"] boolValue];
        self.bxpDeviceInfo = [returnData[@"result"][@"bxp_deviceInfo"] boolValue];
        self.bxpAcc = [returnData[@"result"][@"bxp_acc"] boolValue];
        self.bxpTH = [returnData[@"result"][@"bxp_th"] boolValue];
        self.bxpButton = [returnData[@"result"][@"bxp_button"] boolValue];
        self.bxpTag = [returnData[@"result"][@"bxp_tag"] boolValue];
        self.pir = [returnData[@"result"][@"pir"] boolValue];
        self.other = [returnData[@"result"][@"other"] boolValue];
        // tof / nanoBeacon SM 硬件不支持，保持默认 NO
        dispatch_semaphore_signal(self.semaphore);
    } failedBlock:^(NSError * _Nonnull error) {
        dispatch_semaphore_signal(self.semaphore);
    }];
    dispatch_semaphore_wait(self.semaphore, DISPATCH_TIME_FOREVER);
    return success;
}

#pragma mark - private method

- (void)operationFailedBlockWithMsg:(NSString *)msg block:(void (^)(NSError *error))block {
    moko_dispatch_main_safe(^{
        NSError *error = [[NSError alloc] initWithDomain:@"FilterByRawDataParams"
                                                    code:-999
                                                userInfo:@{@"errorInfo":msg}];
        block(error);
    })
}

#pragma mark - getter

- (dispatch_semaphore_t)semaphore {
    if (!_semaphore) {
        _semaphore = dispatch_semaphore_create(0);
    }
    return _semaphore;
}

- (dispatch_queue_t)readQueue {
    if (!_readQueue) {
        _readQueue = dispatch_queue_create("FilterByRawDataQueue", DISPATCH_QUEUE_SERIAL);
    }
    return _readQueue;
}

@end
