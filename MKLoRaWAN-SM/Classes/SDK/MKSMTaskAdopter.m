//
//  MKSMTaskAdopter.m
//  MKLoRaWAN-SM_Example
//
//  Created by aa on 2024/6/7.
//  Copyright © 2024 aadyx2007@163.com. All rights reserved.
//

#import "MKSMTaskAdopter.h"

#import <CoreBluetooth/CoreBluetooth.h>

#import "MKBLEBaseSDKAdopter.h"
#import "MKBLEBaseSDKDefines.h"

#import "MKSMOperationID.h"
#import "MKSMSDKDataAdopter.h"

NSString *const mk_sm_totalNumKey = @"mk_sm_totalNumKey";
NSString *const mk_sm_totalIndexKey = @"mk_sm_totalIndexKey";
NSString *const mk_sm_contentKey = @"mk_sm_contentKey";

@implementation MKSMTaskAdopter

+ (NSDictionary *)parseReadDataWithCharacteristic:(CBCharacteristic *)characteristic {
    NSData *readData = characteristic.value;
    NSLog(@"+++++%@-----%@",characteristic.UUID.UUIDString,readData);
    if ([characteristic.UUID isEqual:[CBUUID UUIDWithString:@"2A24"]]) {
        //产品型号
        NSString *tempString = [[NSString alloc] initWithData:readData encoding:NSUTF8StringEncoding];
        return [self dataParserGetDataSuccess:@{@"modeID":tempString} operationID:mk_sm_taskReadDeviceModelOperation];
    }
    if ([characteristic.UUID isEqual:[CBUUID UUIDWithString:@"2A26"]]) {
        //firmware
        NSString *tempString = [[NSString alloc] initWithData:readData encoding:NSUTF8StringEncoding];
        return [self dataParserGetDataSuccess:@{@"firmware":tempString} operationID:mk_sm_taskReadFirmwareOperation];
    }
    if ([characteristic.UUID isEqual:[CBUUID UUIDWithString:@"2A27"]]) {
        //hardware
        NSString *tempString = [[NSString alloc] initWithData:readData encoding:NSUTF8StringEncoding];
        return [self dataParserGetDataSuccess:@{@"hardware":tempString} operationID:mk_sm_taskReadHardwareOperation];
    }
    if ([characteristic.UUID isEqual:[CBUUID UUIDWithString:@"2A28"]]) {
        //soft ware
        NSString *tempString = [[NSString alloc] initWithData:readData encoding:NSUTF8StringEncoding];
        return [self dataParserGetDataSuccess:@{@"software":tempString} operationID:mk_sm_taskReadSoftwareOperation];
    }
    if ([characteristic.UUID isEqual:[CBUUID UUIDWithString:@"2A29"]]) {
        //manufacturerKey
        NSString *tempString = [[NSString alloc] initWithData:readData encoding:NSUTF8StringEncoding];
        return [self dataParserGetDataSuccess:@{@"manufacturer":tempString} operationID:mk_sm_taskReadManufacturerOperation];
    }
    if ([characteristic.UUID isEqual:[CBUUID UUIDWithString:@"AA00"]]) {
        //密码相关
        NSString *content = [MKBLEBaseSDKAdopter hexStringFromData:readData];
        NSString *state = @"";
        if (content.length == 10) {
            state = [content substringWithRange:NSMakeRange(8, 2)];
        }
        return [self dataParserGetDataSuccess:@{@"state":state} operationID:mk_sm_connectPasswordOperation];
    }
    if ([characteristic.UUID isEqual:[CBUUID UUIDWithString:@"AA02"]]) {
        return [self parseCustomData:readData];
    }
    return @{};
}

+ (NSDictionary *)parseWriteDataWithCharacteristic:(CBCharacteristic *)characteristic {
    return @{};
}

#pragma mark - 数据解析
+ (NSDictionary *)parseCustomData:(NSData *)readData {
    NSString *readString = [MKBLEBaseSDKAdopter hexStringFromData:readData];
    NSString *headerString = [readString substringWithRange:NSMakeRange(0, 2)];
    if ([headerString isEqualToString:@"ee"]) {
        //分包协议
        return [self parsePacketData:readData];
    }
    if (![headerString isEqualToString:@"ed"]) {
        return @{};
    }
    NSInteger dataLen = [MKBLEBaseSDKAdopter getDecimalWithHex:readString range:NSMakeRange(6, 2)];
    if (readData.length != dataLen + 4) {
        return @{};
    }
    NSString *flag = [readString substringWithRange:NSMakeRange(2, 2)];
    NSString *cmd = [readString substringWithRange:NSMakeRange(4, 2)];
    NSString *content = [readString substringWithRange:NSMakeRange(8, dataLen * 2)];
    //不分包协议
    if ([flag isEqualToString:@"00"]) {
        //读取
        return [self parseCustomReadData:content cmd:cmd data:readData];
    }
    if ([flag isEqualToString:@"01"]) {
        return [self parseCustomConfigData:content cmd:cmd];
    }
    return @{};
}

+ (NSDictionary *)parsePacketData:(NSData *)readData {
    NSString *readString = [MKBLEBaseSDKAdopter hexStringFromData:readData];
    NSString *flag = [readString substringWithRange:NSMakeRange(2, 2)];
    NSString *cmd = [readString substringWithRange:NSMakeRange(4, 2)];
    if ([flag isEqualToString:@"00"]) {
        //读取
        NSString *totalNum = [MKBLEBaseSDKAdopter getDecimalStringWithHex:readString range:NSMakeRange(6, 2)];
        NSString *index = [MKBLEBaseSDKAdopter getDecimalStringWithHex:readString range:NSMakeRange(8, 2)];
        NSInteger len = [MKBLEBaseSDKAdopter getDecimalWithHex:readString range:NSMakeRange(10, 2)];
        if ([index integerValue] >= [totalNum integerValue]) {
            return @{};
        }
        mk_sm_taskOperationID operationID = mk_sm_defaultTaskOperationID;
        
        NSData *subData = [readData subdataWithRange:NSMakeRange(6, len)];
        NSDictionary *resultDic= @{
            mk_sm_totalNumKey:totalNum,
            mk_sm_totalIndexKey:index,
            mk_sm_contentKey:(subData ? subData : [NSData data]),
        };
        if ([cmd isEqualToString:@"58"]) {
            //读取Adv Name过滤规则
            operationID = mk_sm_taskReadFilterAdvNameListOperation;
        }
        return [self dataParserGetDataSuccess:resultDic operationID:operationID];
    }
    if ([flag isEqualToString:@"01"]) {
        //配置
        mk_sm_taskOperationID operationID = mk_sm_defaultTaskOperationID;
        NSString *content = [readString substringWithRange:NSMakeRange(8, 2)];
        BOOL success = [content isEqualToString:@"01"];
        
        if ([cmd isEqualToString:@"58"]) {
            //配置Adv Name过滤规则
            operationID = mk_sm_taskConfigFilterAdvNameListOperation;
        }
        return [self dataParserGetDataSuccess:@{@"success":@(success)} operationID:operationID];
    }
    return @{};
}

+ (NSDictionary *)parseCustomReadData:(NSString *)content cmd:(NSString *)cmd data:(NSData *)data {
    mk_sm_taskOperationID operationID = mk_sm_defaultTaskOperationID;
    NSDictionary *resultDic = @{};
    
    if ([cmd isEqualToString:@"01"]) {
        
    }else if ([cmd isEqualToString:@"3e"]) {
        //读取从机工作状态
        NSString *status = [MKBLEBaseSDKAdopter getDecimalStringWithHex:content range:NSMakeRange(0, content.length)];
        resultDic = @{
            @"status":status,
        };
        operationID = mk_sm_taskReadParkingPartStatusOperation;
    }else if ([cmd isEqualToString:@"3f"]) {
        //读取停车检测灵敏度
        NSString *sensitivity = [MKBLEBaseSDKAdopter getDecimalStringWithHex:content range:NSMakeRange(0, content.length)];
        resultDic = @{
            @"sensitivity":sensitivity,
        };
        operationID = mk_sm_taskReadParkingDetectionSensitivityOperation;
    }else if ([cmd isEqualToString:@"40"]) {
        //读取停车检测模式
        NSString *alogorithms = [MKBLEBaseSDKAdopter getDecimalStringWithHex:content range:NSMakeRange(0, content.length)];
        resultDic = @{
            @"alogorithms":alogorithms,
        };
        operationID = mk_sm_taskReadParkingDetectionAlogorithmsOperation;
    }else if ([cmd isEqualToString:@"41"]) {
        //读取停车检测周期
        NSString *alogorithms = [MKBLEBaseSDKAdopter getDecimalStringWithHex:content range:NSMakeRange(0, content.length)];
        resultDic = @{
            @"cycle":alogorithms,
        };
        operationID = mk_sm_taskReadParkingDetectionCycleOperation;
    }else if ([cmd isEqualToString:@"42"]) {
        //读取停车检测确认周期
        NSString *alogorithms = [MKBLEBaseSDKAdopter getDecimalStringWithHex:content range:NSMakeRange(0, content.length)];
        resultDic = @{
            @"duration":alogorithms,
        };
        operationID = mk_sm_taskReadParkingDetectionConfirmationDurationOperation;
    }else if ([cmd isEqualToString:@"43"]) {
        //读取停车检测阈值
        NSString *xAxis = [MKBLEBaseSDKAdopter getDecimalStringWithHex:content range:NSMakeRange(0, 4)];
        NSString *yAxis = [MKBLEBaseSDKAdopter getDecimalStringWithHex:content range:NSMakeRange(4, 4)];
        NSString *zAxis = [MKBLEBaseSDKAdopter getDecimalStringWithHex:content range:NSMakeRange(8, 4)];
        resultDic = @{
            @"xAxis":xAxis,
            @"yAxis":yAxis,
            @"zAxis":zAxis,
        };
        operationID = mk_sm_taskReadParkingDetectionThresholdOperation;
    }else if ([cmd isEqualToString:@"44"]) {
        //读取车位类型
        NSString *type = [MKBLEBaseSDKAdopter getDecimalStringWithHex:content range:NSMakeRange(0, content.length)];
        resultDic = @{
            @"type":type,
        };
        operationID = mk_sm_taskReadParkingSlotTypeOperation;
    }else if ([cmd isEqualToString:@"45"]) {
        //读取自校准功能开关
        BOOL isOn = [content isEqualToString:@"01"];
        resultDic = @{
            @"isOn":@(isOn),
        };
        operationID = mk_sm_taskReadSelfCalibrationSwitchOperation;
    }else if ([cmd isEqualToString:@"46"]) {
        //读取自校准触发值
        NSString *value = [MKBLEBaseSDKAdopter getDecimalStringWithHex:content range:NSMakeRange(0, content.length)];
        resultDic = @{
            @"value":value,
        };
        operationID = mk_sm_taskReadSelfCalibrationTriggerValueOperation;
    }else if ([cmd isEqualToString:@"47"]) {
        //读取自校准延时采样时间
        NSString *time = [MKBLEBaseSDKAdopter getDecimalStringWithHex:content range:NSMakeRange(0, content.length)];
        resultDic = @{
            @"time":time,
        };
        operationID = mk_sm_taskReadSelfCalibrationDelayTimeOperation;
    }else if ([cmd isEqualToString:@"49"]) {
        //读取从机日志开关
        BOOL isOn = [content isEqualToString:@"01"];
        resultDic = @{
            @"isOn":@(isOn),
        };
        operationID = mk_sm_taskReadParkingSystemLogsOperation;
    }else if ([cmd isEqualToString:@"14"]) {
        //读取时区
        resultDic = @{
            @"timeZone":[MKBLEBaseSDKAdopter signedHexTurnString:content],
        };
        operationID = mk_sm_taskReadTimeZoneOperation;
    }else if ([cmd isEqualToString:@"15"]) {
        //读取MAC地址
        NSString *macAddress = [NSString stringWithFormat:@"%@:%@:%@:%@:%@:%@",[content substringWithRange:NSMakeRange(0, 2)],[content substringWithRange:NSMakeRange(2, 2)],[content substringWithRange:NSMakeRange(4, 2)],[content substringWithRange:NSMakeRange(6, 2)],[content substringWithRange:NSMakeRange(8, 2)],[content substringWithRange:NSMakeRange(10, 2)]];
        resultDic = @{@"macAddress":[macAddress uppercaseString]};
        operationID = mk_sm_taskReadMacAddressOperation;
    }else if ([cmd isEqualToString:@"16"]) {
        //读取自检故障原因
//        NSString *status = [MKBLEBaseSDKAdopter getDecimalStringWithHex:content range:NSMakeRange(0, content.length)];
        resultDic = @{
            @"status":content,
        };
        operationID = mk_sm_taskReadSelftestStatusOperation;
    }else if ([cmd isEqualToString:@"17"]) {
        //读取产测状态
        NSString *status = [MKBLEBaseSDKAdopter getDecimalStringWithHex:content range:NSMakeRange(0, content.length)];
        resultDic = @{
            @"status":status,
        };
        operationID = mk_sm_taskReadPCBAStatusOperation;
    }else if ([cmd isEqualToString:@"19"]) {
        //读取电池电压
        resultDic = @{
            @"voltage":[MKBLEBaseSDKAdopter getDecimalStringWithHex:content range:NSMakeRange(0, content.length)],
        };
        operationID = mk_sm_taskReadBatteryVoltageOperation;
    }else if ([cmd isEqualToString:@"1b"]) {
        //读取关机信息上报
        BOOL isOn = [content isEqualToString:@"01"];
        resultDic = @{
            @"isOn":@(isOn),
        };
        operationID = mk_sm_taskReadShutdownPayloadStatusOperation;
    }else if ([cmd isEqualToString:@"1c"]) {
        //读取低电触发心跳开关状态
        BOOL isOn = [content isEqualToString:@"01"];
        resultDic = @{
            @"isOn":@(isOn),
        };
        operationID = mk_sm_taskReadLowPowerPayloadStatusOperation;
    }else if ([cmd isEqualToString:@"1d"]) {
        //读取设备心跳间隔
        resultDic = @{
            @"interval":[MKBLEBaseSDKAdopter getDecimalStringWithHex:content range:NSMakeRange(0, content.length)],
        };
        operationID = mk_sm_taskReadHeartbeatIntervalOperation;
    }else if ([cmd isEqualToString:@"1e"]) {
        //读取停车检测包上报类型
        BOOL parkingStatus = [[content substringWithRange:NSMakeRange(0, 2)] isEqualToString:@"01"];
        BOOL beaconStatus = [[content substringWithRange:NSMakeRange(2, 2)] isEqualToString:@"01"];
        resultDic = @{
            @"parkingStatus":@(parkingStatus),
            @"beaconStatus":@(beaconStatus)
        };
        operationID = mk_sm_taskReadParkingDetectionPackageOperation;
    }else if ([cmd isEqualToString:@"1f"]) {
        //读取蓝牙定位超时时间
        resultDic = @{
            @"timeout":[MKBLEBaseSDKAdopter getDecimalStringWithHex:content range:NSMakeRange(0, content.length)],
        };
        operationID = mk_sm_taskReadBlePositioningTimeoutOperation;
    }else if ([cmd isEqualToString:@"20"]) {
        //读取蓝牙定位MAC数量
        resultDic = @{
            @"number":[MKBLEBaseSDKAdopter getDecimalStringWithHex:content range:NSMakeRange(0, content.length)],
        };
        operationID = mk_sm_taskReadBlePositioningNumberOfMacOperation;
    }else if ([cmd isEqualToString:@"21"]) {
        //读取无车校准状态
        BOOL status = [content isEqualToString:@"01"];
        resultDic = @{
            @"status":@(status),
        };
        operationID = mk_sm_taskReadCalibrationStatusOperation;
    }else if ([cmd isEqualToString:@"22"]) {
        //读取从机版本
        NSString *firmware = [MKBLEBaseSDKAdopter getDecimalStringWithHex:content range:NSMakeRange(0, 2)];
        NSString *hardware = [MKBLEBaseSDKAdopter getDecimalStringWithHex:content range:NSMakeRange(2, 2)];
        NSString *protocolVersion = [MKBLEBaseSDKAdopter getDecimalStringWithHex:content range:NSMakeRange(4, 2)];
        resultDic = @{
            @"firmware":firmware,
            @"hardware":hardware,
            @"protocolVersion":protocolVersion,
        };
        operationID = mk_sm_taskReadSlaveSystemInfoOperation;
    }else if ([cmd isEqualToString:@"30"]) {
        //读取密码开关
        BOOL need = ([content isEqualToString:@"01"]);
        resultDic = @{
            @"need":@(need)
        };
        operationID = mk_sm_taskReadConnectationNeedPasswordOperation;
    }else if ([cmd isEqualToString:@"31"]) {
        //读取密码
        NSData *passwordData = [data subdataWithRange:NSMakeRange(4, data.length - 4)];
        NSString *password = [[NSString alloc] initWithData:passwordData encoding:NSUTF8StringEncoding];
        resultDic = @{
            @"password":(MKValidStr(password) ? password : @""),
        };
        operationID = mk_sm_taskReadPasswordOperation;
    }else if ([cmd isEqualToString:@"32"]) {
        //读取广播超时时长
        resultDic = @{
            @"timeout":[MKBLEBaseSDKAdopter getDecimalStringWithHex:content range:NSMakeRange(0, content.length)],
        };
        operationID = mk_sm_taskReadBroadcastTimeoutOperation;
    }else if ([cmd isEqualToString:@"33"]) {
        //读取设备Tx Power
        NSString *txPower = [MKSMSDKDataAdopter fetchTxPowerValueString:content];
        resultDic = @{@"txPower":txPower};
        operationID = mk_sm_taskReadTxPowerOperation;
    }else if ([cmd isEqualToString:@"34"]) {
        //读取设备广播名称
        NSData *nameData = [data subdataWithRange:NSMakeRange(4, data.length - 4)];
        NSString *deviceName = [[NSString alloc] initWithData:nameData encoding:NSUTF8StringEncoding];
        resultDic = @{
            @"deviceName":(MKValidStr(deviceName) ? deviceName : @""),
        };
        operationID = mk_sm_taskReadDeviceNameOperation;
    }else if ([cmd isEqualToString:@"35"]) {
        //读取广播间隔
        resultDic = @{
            @"interval":[MKBLEBaseSDKAdopter getDecimalStringWithHex:content range:NSMakeRange(0, content.length)],
        };
        operationID = mk_sm_taskReadAdvIntervalOperation;
    }else if ([cmd isEqualToString:@"50"]) {
        //读取蓝牙扫描phy选择
        NSString *phyType = [MKBLEBaseSDKAdopter getDecimalStringWithHex:content range:NSMakeRange(0, content.length)];
        resultDic = @{@"phyType":phyType};
        operationID = mk_sm_taskReadScanningPHYTypeOperation;
    }else if ([cmd isEqualToString:@"51"]) {
        //读取RSSI过滤规则
        resultDic = @{
            @"rssi":[NSString stringWithFormat:@"%ld",(long)[[MKBLEBaseSDKAdopter signedHexTurnString:content] integerValue]],
        };
        operationID = mk_sm_taskReadRssiFilterValueOperation;
    }else if ([cmd isEqualToString:@"52"]) {
        //读取广播内容过滤逻辑
        resultDic = @{
            @"relationship":[MKBLEBaseSDKAdopter getDecimalStringWithHex:content range:NSMakeRange(0, content.length)],
        };
        operationID = mk_sm_taskReadFilterRelationshipOperation;
    }else if ([cmd isEqualToString:@"53"]) {
        //读取精准过滤MAC开关
        BOOL isOn = ([content isEqualToString:@"01"]);
        resultDic = @{
            @"isOn":@(isOn)
        };
        operationID = mk_sm_taskReadFilterByMacPreciseMatchOperation;
    }else if ([cmd isEqualToString:@"54"]) {
        //读取反向过滤MAC开关
        BOOL isOn = ([content isEqualToString:@"01"]);
        resultDic = @{
            @"isOn":@(isOn)
        };
        operationID = mk_sm_taskReadFilterByMacReverseFilterOperation;
    }else if ([cmd isEqualToString:@"55"]) {
        //读取MAC过滤列表
        NSArray *macList = [MKSMSDKDataAdopter parseFilterMacList:content];
        resultDic = @{
            @"macList":(MKValidArray(macList) ? macList : @[]),
        };
        operationID = mk_sm_taskReadFilterMACAddressListOperation;
    }else if ([cmd isEqualToString:@"56"]) {
        //读取精准过滤Adv Name开关
        BOOL isOn = ([content isEqualToString:@"01"]);
        resultDic = @{
            @"isOn":@(isOn)
        };
        operationID = mk_sm_taskReadFilterByAdvNamePreciseMatchOperation;
    }else if ([cmd isEqualToString:@"57"]) {
        //读取反向过滤Adv Name开关
        BOOL isOn = ([content isEqualToString:@"01"]);
        resultDic = @{
            @"isOn":@(isOn)
        };
        operationID = mk_sm_taskReadFilterByAdvNameReverseFilterOperation;
    }else if ([cmd isEqualToString:@"59"]) {
        //读取过滤设备类型开关
        BOOL iBeacon = ([[content substringWithRange:NSMakeRange(0, 2)] isEqualToString:@"01"]);
        BOOL uid = ([[content substringWithRange:NSMakeRange(2, 2)] isEqualToString:@"01"]);
        BOOL url = ([[content substringWithRange:NSMakeRange(4, 2)] isEqualToString:@"01"]);
        BOOL tlm = ([[content substringWithRange:NSMakeRange(6, 2)] isEqualToString:@"01"]);
        BOOL bxp_beacon = ([[content substringWithRange:NSMakeRange(8, 2)] isEqualToString:@"01"]);
        BOOL bxp_deviceInfo = ([[content substringWithRange:NSMakeRange(10, 2)] isEqualToString:@"01"]);
        BOOL bxp_acc = ([[content substringWithRange:NSMakeRange(12, 2)] isEqualToString:@"01"]);
        BOOL bxp_th = ([[content substringWithRange:NSMakeRange(14, 2)] isEqualToString:@"01"]);
        BOOL bxp_button = ([[content substringWithRange:NSMakeRange(16, 2)] isEqualToString:@"01"]);
        BOOL bxp_tag = ([[content substringWithRange:NSMakeRange(18, 2)] isEqualToString:@"01"]);
        BOOL pir = ([[content substringWithRange:NSMakeRange(20, 2)] isEqualToString:@"01"]);
        BOOL other = ([[content substringWithRange:NSMakeRange(22, 2)] isEqualToString:@"01"]);
        resultDic = @{
            @"iBeacon":@(iBeacon),
            @"uid":@(uid),
            @"url":@(url),
            @"tlm":@(tlm),
            @"bxp_beacon":@(bxp_beacon),
            @"bxp_deviceInfo":@(bxp_deviceInfo),
            @"bxp_acc":@(bxp_acc),
            @"bxp_th":@(bxp_th),
            @"bxp_button":@(bxp_button),
            @"bxp_tag":@(bxp_tag),
            @"pir":@(pir),
            @"other":@(other)
        };
        operationID = mk_sm_taskReadFilterTypeStatusOperation;
    }else if ([cmd isEqualToString:@"5a"]) {
        //读取iBeacon类型过滤开关
        BOOL isOn = ([content isEqualToString:@"01"]);
        resultDic = @{
            @"isOn":@(isOn)
        };
        operationID = mk_sm_taskReadFilterByBeaconStatusOperation;
    }else if ([cmd isEqualToString:@"5b"]) {
        //读取iBeacon类型过滤的Major范围
        NSString *minValue = [MKBLEBaseSDKAdopter getDecimalStringWithHex:content range:NSMakeRange(0, 4)];
        NSString *maxValue = [MKBLEBaseSDKAdopter getDecimalStringWithHex:content range:NSMakeRange(4, 4)];
        resultDic = @{
            @"maxValue":maxValue,
            @"minValue":minValue,
        };
        operationID = mk_sm_taskReadFilterByBeaconMajorRangeOperation;
    }else if ([cmd isEqualToString:@"5c"]) {
        //读取iBeacon类型过滤的Minor范围
        NSString *minValue = [MKBLEBaseSDKAdopter getDecimalStringWithHex:content range:NSMakeRange(0, 4)];
        NSString *maxValue = [MKBLEBaseSDKAdopter getDecimalStringWithHex:content range:NSMakeRange(4, 4)];
        resultDic = @{
            @"maxValue":maxValue,
            @"minValue":minValue,
        };
        operationID = mk_sm_taskReadFilterByBeaconMinorRangeOperation;
    }else if ([cmd isEqualToString:@"5d"]) {
        //读取iBeacon类型过滤的UUID
        resultDic = @{
            @"uuid":content,
        };
        operationID = mk_sm_taskReadFilterByBeaconUUIDOperation;
    }else if ([cmd isEqualToString:@"5e"]) {
        //读取UID类型过滤开关
        BOOL isOn = ([content isEqualToString:@"01"]);
        resultDic = @{
            @"isOn":@(isOn)
        };
        operationID = mk_sm_taskReadFilterByUIDStatusOperation;
    }else if ([cmd isEqualToString:@"5f"]) {
        //读取UID类型过滤的Namespace ID
        resultDic = @{
            @"namespaceID":content,
        };
        operationID = mk_sm_taskReadFilterByUIDNamespaceIDOperation;
    }else if ([cmd isEqualToString:@"60"]) {
        //读取UID类型过滤的Instance ID
        resultDic = @{
            @"instanceID":content,
        };
        operationID = mk_sm_taskReadFilterByUIDInstanceIDOperation;
    }else if ([cmd isEqualToString:@"61"]) {
        //读取URL类型过滤开关
        BOOL isOn = ([content isEqualToString:@"01"]);
        resultDic = @{
            @"isOn":@(isOn)
        };
        operationID = mk_sm_taskReadFilterByURLStatusOperation;
    }else if ([cmd isEqualToString:@"62"]) {
        //读取URL类型过滤内容
        NSString *url = @"";
        if (content.length > 0) {
            NSData *urlData = [data subdataWithRange:NSMakeRange(4, data.length - 4)];
            url = [[NSString alloc] initWithData:urlData encoding:NSUTF8StringEncoding];
        }
        resultDic = @{
            @"url":(MKValidStr(url) ? url : @""),
        };
        operationID = mk_sm_taskReadFilterByURLContentOperation;
    }else if ([cmd isEqualToString:@"63"]) {
        //读取TLM类型过滤开关
        BOOL isOn = ([content isEqualToString:@"01"]);
        resultDic = @{
            @"isOn":@(isOn)
        };
        operationID = mk_sm_taskReadFilterByTLMStatusOperation;
    }else if ([cmd isEqualToString:@"64"]) {
        //读取TLM过滤数据类型
        NSString *version = [MKBLEBaseSDKAdopter getDecimalStringWithHex:content range:NSMakeRange(0, content.length)];
        resultDic = @{
            @"version":version
        };
        operationID = mk_sm_taskReadFilterByTLMVersionOperation;
    }else if ([cmd isEqualToString:@"65"]) {
        //读取BXP-iBeacon类型过滤开关
        BOOL isOn = ([content isEqualToString:@"01"]);
        resultDic = @{
            @"isOn":@(isOn)
        };
        operationID = mk_sm_taskReadFilterByBXPBeaconStatusOperation;
    }else if ([cmd isEqualToString:@"66"]) {
        //读取BXP-iBeacon类型过滤的Major范围
        NSString *minValue = [MKBLEBaseSDKAdopter getDecimalStringWithHex:content range:NSMakeRange(0, 4)];
        NSString *maxValue = [MKBLEBaseSDKAdopter getDecimalStringWithHex:content range:NSMakeRange(4, 4)];
        resultDic = @{
            @"maxValue":maxValue,
            @"minValue":minValue,
        };
        operationID = mk_sm_taskReadFilterByBXPBeaconMajorRangeOperation;
    }else if ([cmd isEqualToString:@"67"]) {
        //读取iBeacon类型过滤的Minor范围
        NSString *minValue = [MKBLEBaseSDKAdopter getDecimalStringWithHex:content range:NSMakeRange(0, 4)];
        NSString *maxValue = [MKBLEBaseSDKAdopter getDecimalStringWithHex:content range:NSMakeRange(4, 4)];
        resultDic = @{
            @"maxValue":maxValue,
            @"minValue":minValue,
        };
        operationID = mk_sm_taskReadFilterByBXPBeaconMinorRangeOperation;
    }else if ([cmd isEqualToString:@"68"]) {
        //读取iBeacon类型过滤的UUID
        resultDic = @{
            @"uuid":content,
        };
        operationID = mk_sm_taskReadFilterByBXPBeaconUUIDOperation;
    }else if ([cmd isEqualToString:@"6c"]) {
        //读取BXP-Button过滤条件开关
        BOOL isOn = ([content isEqualToString:@"01"]);
        resultDic = @{
            @"isOn":@(isOn)
        };
        operationID = mk_sm_taskReadBXPButtonFilterStatusOperation;
    }else if ([cmd isEqualToString:@"6d"]) {
        //读取BXP-Button报警过滤开关
        BOOL singlePresse = ([[content substringWithRange:NSMakeRange(0, 2)] isEqualToString:@"01"]);
        BOOL doublePresse = ([[content substringWithRange:NSMakeRange(2, 2)] isEqualToString:@"01"]);
        BOOL longPresse = ([[content substringWithRange:NSMakeRange(4, 2)] isEqualToString:@"01"]);
        BOOL abnormal = ([[content substringWithRange:NSMakeRange(6, 2)] isEqualToString:@"01"]);
        resultDic = @{
            @"singlePresse":@(singlePresse),
            @"doublePresse":@(doublePresse),
            @"longPresse":@(longPresse),
            @"abnormal":@(abnormal),
        };
        operationID = mk_sm_taskReadBXPButtonAlarmFilterStatusOperation;
    }else if ([cmd isEqualToString:@"6e"]) {
        //读取BXP-TagID类型开关
        BOOL isOn = ([content isEqualToString:@"01"]);
        resultDic = @{
            @"isOn":@(isOn)
        };
        operationID = mk_sm_taskReadFilterByBXPTagIDStatusOperation;
    }else if ([cmd isEqualToString:@"6f"]) {
        //读取BXP-TagID类型精准过滤tagID开关
        BOOL isOn = ([content isEqualToString:@"01"]);
        resultDic = @{
            @"isOn":@(isOn)
        };
        operationID = mk_sm_taskReadPreciseMatchTagIDStatusOperation;
    }else if ([cmd isEqualToString:@"70"]) {
        //读取读取BXP-TagID类型反向过滤tagID开关
        BOOL isOn = ([content isEqualToString:@"01"]);
        resultDic = @{
            @"isOn":@(isOn)
        };
        operationID = mk_sm_taskReadReverseFilterTagIDStatusOperation;
    }else if ([cmd isEqualToString:@"71"]) {
        //读取BXP-TagID过滤规则
        NSArray *tagIDList = [MKSMSDKDataAdopter parseFilterMacList:content];
        resultDic = @{
            @"tagIDList":(MKValidArray(tagIDList) ? tagIDList : @[]),
        };
        operationID = mk_sm_taskReadFilterBXPTagIDListOperation;
    }else if ([cmd isEqualToString:@"72"]) {
        //读取PIR过滤开关
        BOOL isOn = ([content isEqualToString:@"01"]);
        resultDic = @{
            @"isOn":@(isOn)
        };
        operationID = mk_sm_taskReadFilterByPirStatusOperation;
    }else if ([cmd isEqualToString:@"73"]) {
        //读取PIR设备过滤sensor_detection_status
        NSString *status = [MKBLEBaseSDKAdopter getDecimalStringWithHex:content range:NSMakeRange(0, content.length)];
        resultDic = @{
            @"status":status,
        };
        operationID = mk_sm_taskReadFilterByPirDetectionStatusOperation;
    }else if ([cmd isEqualToString:@"74"]) {
        //读取PIR设备过滤sensor_sensitivity
        NSString *sensitivity = [MKBLEBaseSDKAdopter getDecimalStringWithHex:content range:NSMakeRange(0, content.length)];
        resultDic = @{
            @"sensitivity":sensitivity,
        };
        operationID = mk_sm_taskReadFilterByPirSensorSensitivityOperation;
    }else if ([cmd isEqualToString:@"75"]) {
        //读取PIR设备过滤door_status
        NSString *status = [MKBLEBaseSDKAdopter getDecimalStringWithHex:content range:NSMakeRange(0, content.length)];
        resultDic = @{
            @"status":status,
        };
        operationID = mk_sm_taskReadFilterByPirDoorStatusOperation;
    }else if ([cmd isEqualToString:@"76"]) {
        //读取PIR设备过滤delay_response_status
        NSString *status = [MKBLEBaseSDKAdopter getDecimalStringWithHex:content range:NSMakeRange(0, content.length)];
        resultDic = @{
            @"status":status,
        };
        operationID = mk_sm_taskReadFilterByPirDelayResponseStatusOperation;
    }else if ([cmd isEqualToString:@"77"]) {
        //读取PIR设备Major过滤范围
        NSString *minValue = [MKBLEBaseSDKAdopter getDecimalStringWithHex:content range:NSMakeRange(0, 4)];
        NSString *maxValue = [MKBLEBaseSDKAdopter getDecimalStringWithHex:content range:NSMakeRange(4, 4)];
        resultDic = @{
            @"maxValue":maxValue,
            @"minValue":minValue,
        };
        operationID = mk_sm_taskReadFilterByPirMajorRangeOperation;
    }else if ([cmd isEqualToString:@"78"]) {
        //读取PIR设备Minor过滤范围
        NSString *minValue = [MKBLEBaseSDKAdopter getDecimalStringWithHex:content range:NSMakeRange(0, 4)];
        NSString *maxValue = [MKBLEBaseSDKAdopter getDecimalStringWithHex:content range:NSMakeRange(4, 4)];
        resultDic = @{
            @"maxValue":maxValue,
            @"minValue":minValue,
        };
        operationID = mk_sm_taskReadFilterByPirMinorRangeOperation;
    }else if ([cmd isEqualToString:@"79"]) {
        //读取Other过滤条件开关
        BOOL isOn = ([content isEqualToString:@"01"]);
        resultDic = @{
            @"isOn":@(isOn)
        };
        operationID = mk_sm_taskReadFilterByOtherStatusOperation;
    }else if ([cmd isEqualToString:@"7a"]) {
        //读取Other过滤条件的逻辑关系
        NSString *relationship = [MKSMSDKDataAdopter parseOtherRelationship:content];
        resultDic = @{
            @"relationship":relationship,
        };
        operationID = mk_sm_taskReadFilterByOtherRelationshipOperation;
    }else if ([cmd isEqualToString:@"7b"]) {
        //读取Other的过滤条件列表
        NSArray *conditionList = [MKSMSDKDataAdopter parseOtherFilterConditionList:content];
        resultDic = @{
            @"conditionList":conditionList,
        };
        operationID = mk_sm_taskReadFilterByOtherConditionsOperation;
    }else if ([cmd isEqualToString:@"90"]) {
        //读取LoRaWAN网络状态
        resultDic = @{
            @"status":[MKBLEBaseSDKAdopter getDecimalStringWithHex:content range:NSMakeRange(0, content.length)],
        };
        operationID = mk_sm_taskReadLorawanNetworkStatusOperation;
    }else if ([cmd isEqualToString:@"91"]) {
        //读取LoRaWAN频段
        resultDic = @{
            @"region":[MKBLEBaseSDKAdopter getDecimalStringWithHex:content range:NSMakeRange(0, content.length)],
        };
        operationID = mk_sm_taskReadLorawanRegionOperation;
    }else if ([cmd isEqualToString:@"92"]) {
        //读取LoRaWAN入网类型
        resultDic = @{
            @"modem":[MKBLEBaseSDKAdopter getDecimalStringWithHex:content range:NSMakeRange(0, content.length)],
        };
        operationID = mk_sm_taskReadLorawanModemOperation;
    }else if ([cmd isEqualToString:@"93"]) {
        //读取LoRaWAN DEVEUI
        resultDic = @{
            @"devEUI":content,
        };
        operationID = mk_sm_taskReadLorawanDEVEUIOperation;
    }else if ([cmd isEqualToString:@"94"]) {
        //读取LoRaWAN APPEUI
        resultDic = @{
            @"appEUI":content
        };
        operationID = mk_sm_taskReadLorawanAPPEUIOperation;
    }else if ([cmd isEqualToString:@"95"]) {
        //读取LoRaWAN APPKEY
        resultDic = @{
            @"appKey":content
        };
        operationID = mk_sm_taskReadLorawanAPPKEYOperation;
    }else if ([cmd isEqualToString:@"96"]) {
        //读取LoRaWAN DEVADDR
        resultDic = @{
            @"devAddr":content
        };
        operationID = mk_sm_taskReadLorawanDEVADDROperation;
    }else if ([cmd isEqualToString:@"97"]) {
        //读取LoRaWAN APPSKEY
        resultDic = @{
            @"appSkey":content
        };
        operationID = mk_sm_taskReadLorawanAPPSKEYOperation;
    }else if ([cmd isEqualToString:@"98"]) {
        //读取LoRaWAN nwkSkey
        resultDic = @{
            @"nwkSkey":content
        };
        operationID = mk_sm_taskReadLorawanNWKSKEYOperation;
    }else if ([cmd isEqualToString:@"99"]) {
        //读取LoRaWAN CH
        resultDic = @{
            @"CHL":[MKBLEBaseSDKAdopter getDecimalStringWithHex:content range:NSMakeRange(0, 2)],
            @"CHH":[MKBLEBaseSDKAdopter getDecimalStringWithHex:content range:NSMakeRange(2, 2)]
        };
        operationID = mk_sm_taskReadLorawanCHOperation;
    }else if ([cmd isEqualToString:@"9a"]) {
        //读取LoRaWAN DR
        resultDic = @{
            @"DR":[MKBLEBaseSDKAdopter getDecimalStringWithHex:content range:NSMakeRange(0, content.length)],
        };
        operationID = mk_sm_taskReadLorawanDROperation;
    }else if ([cmd isEqualToString:@"9b"]) {
        //读取LoRaWAN 数据发送策略
        BOOL isOn = ([[content substringWithRange:NSMakeRange(0, 2)] isEqualToString:@"01"]);
        NSString *transmissions = [MKBLEBaseSDKAdopter getDecimalStringWithHex:content range:NSMakeRange(2, 2)];
        NSString *DRL = [MKBLEBaseSDKAdopter getDecimalStringWithHex:content range:NSMakeRange(4, 2)];
        NSString *DRH = [MKBLEBaseSDKAdopter getDecimalStringWithHex:content range:NSMakeRange(6, 2)];
        resultDic = @{
            @"isOn":@(isOn),
            @"transmissions":transmissions,
            @"DRL":DRL,
            @"DRH":DRH,
        };
        operationID = mk_sm_taskReadLorawanUplinkStrategyOperation;
    }else if ([cmd isEqualToString:@"9c"]) {
        //读取LoRaWAN duty cycle
        BOOL isOn = ([content isEqualToString:@"01"]);
        resultDic = @{
            @"isOn":@(isOn)
        };
        operationID = mk_sm_taskReadLorawanDutyCycleStatusOperation;
    }else if ([cmd isEqualToString:@"9d"]) {
        //读取ADR_ACK_LIMIT
        resultDic = @{
            @"value":[MKBLEBaseSDKAdopter getDecimalStringWithHex:content range:NSMakeRange(0, content.length)],
        };
        operationID = mk_sm_taskReadLorawanADRACKLimitOperation;
    }else if ([cmd isEqualToString:@"9e"]) {
        //读取ADR_ACK_DELAY
        resultDic = @{
            @"value":[MKBLEBaseSDKAdopter getDecimalStringWithHex:content range:NSMakeRange(0, content.length)],
        };
        operationID = mk_sm_taskReadLorawanADRACKDelayOperation;
    }else if ([cmd isEqualToString:@"9f"]) {
        //读取LoRaWAN devtime指令同步间隔
        resultDic = @{
            @"interval":[MKBLEBaseSDKAdopter getDecimalStringWithHex:content range:NSMakeRange(0, content.length)],
        };
        operationID = mk_sm_taskReadLorawanDevTimeSyncIntervalOperation;
    }else if ([cmd isEqualToString:@"a0"]) {
        //读取LoRaWAN LinkCheckReq指令间隔
        resultDic = @{
            @"interval":[MKBLEBaseSDKAdopter getDecimalStringWithHex:content range:NSMakeRange(0, content.length)],
        };
        operationID = mk_sm_taskReadLorawanNetworkCheckIntervalOperation;
    }else if ([cmd isEqualToString:@"a1"]) {
        //读取心跳数据包上行配置
        resultDic = @{
            @"type":[MKBLEBaseSDKAdopter getDecimalStringWithHex:content range:NSMakeRange(0, 2)],
            @"retransmissionTimes":[MKBLEBaseSDKAdopter getDecimalStringWithHex:content range:NSMakeRange(2, 2)],
        };
        operationID = mk_sm_taskReadHeartbeatPayloadDataOperation;
    }else if ([cmd isEqualToString:@"a2"]) {
        //读取车位信息包上行配置
        resultDic = @{
            @"type":[MKBLEBaseSDKAdopter getDecimalStringWithHex:content range:NSMakeRange(0, 2)],
            @"retransmissionTimes":[MKBLEBaseSDKAdopter getDecimalStringWithHex:content range:NSMakeRange(2, 2)],
        };
        operationID = mk_sm_taskReadParkingInfoPayloadDataOperation;
    }else if ([cmd isEqualToString:@"a3"]) {
        //读取车位Beacon信息包上行配置
        resultDic = @{
            @"type":[MKBLEBaseSDKAdopter getDecimalStringWithHex:content range:NSMakeRange(0, 2)],
            @"retransmissionTimes":[MKBLEBaseSDKAdopter getDecimalStringWithHex:content range:NSMakeRange(2, 2)],
        };
        operationID = mk_sm_taskReadBeaconPayloadDataOperation;
    }else if ([cmd isEqualToString:@"a4"]) {
        //读取低电状态数据包上行配置
        resultDic = @{
            @"type":[MKBLEBaseSDKAdopter getDecimalStringWithHex:content range:NSMakeRange(0, 2)],
            @"retransmissionTimes":[MKBLEBaseSDKAdopter getDecimalStringWithHex:content range:NSMakeRange(2, 2)],
        };
        operationID = mk_sm_taskReadLowPowerPayloadDataOperation;
    }else if ([cmd isEqualToString:@"a5"]) {
        //读取关机信息包上行配置
        resultDic = @{
            @"type":[MKBLEBaseSDKAdopter getDecimalStringWithHex:content range:NSMakeRange(0, 2)],
            @"retransmissionTimes":[MKBLEBaseSDKAdopter getDecimalStringWithHex:content range:NSMakeRange(2, 2)],
        };
        operationID = mk_sm_taskReadShutDownPayloadDataOperation;
    }else if ([cmd isEqualToString:@"a6"]) {
        //读取事件信息包上行配置
        resultDic = @{
            @"type":[MKBLEBaseSDKAdopter getDecimalStringWithHex:content range:NSMakeRange(0, 2)],
            @"retransmissionTimes":[MKBLEBaseSDKAdopter getDecimalStringWithHex:content range:NSMakeRange(2, 2)],
        };
        operationID = mk_sm_taskReadEventPayloadDataOperation;
    }
    
    return [self dataParserGetDataSuccess:resultDic operationID:operationID];
}

+ (NSDictionary *)parseCustomConfigData:(NSString *)content cmd:(NSString *)cmd {
    mk_sm_taskOperationID operationID = mk_sm_defaultTaskOperationID;
    BOOL success = [content isEqualToString:@"01"];
    
    if ([cmd isEqualToString:@"01"]) {
        //
    }else if ([cmd isEqualToString:@"10"]) {
        //关机
        operationID = mk_sm_taskPowerOffOperation;
    }else if ([cmd isEqualToString:@"11"]) {
        //配置LoRaWAN 入网
        operationID = mk_sm_taskRestartDeviceOperation;
    }else if ([cmd isEqualToString:@"12"]) {
        //恢复出厂设置
        operationID = mk_sm_taskFactoryResetOperation;
    }else if ([cmd isEqualToString:@"13"]) {
        //配置时间戳
        operationID = mk_sm_taskConfigDeviceTimeOperation;
    }else if ([cmd isEqualToString:@"14"]) {
        //配置时区
        operationID = mk_sm_taskConfigTimeZoneOperation;
    }else if ([cmd isEqualToString:@"1b"]) {
        //配置关机信息上报状态
        operationID = mk_sm_taskConfigShutdownPayloadStatusOperation;
    }else if ([cmd isEqualToString:@"1c"]) {
        //配置低电触发心跳开关状态
        operationID = mk_sm_taskConfigLowPowerPayloadStatusOperation;
    }else if ([cmd isEqualToString:@"1d"]) {
        //配置设备心跳间隔
        operationID = mk_sm_taskConfigHeartbeatIntervalOperation;
    }else if ([cmd isEqualToString:@"1e"]) {
        //配置停车检测包上报类型
        operationID = mk_sm_taskConfigParkingDetectionPackageOperation;
    }else if ([cmd isEqualToString:@"1f"]) {
        //配置蓝牙定位超时时间
        operationID = mk_sm_taskConfigBlePositioningTimeoutOperation;
    }else if ([cmd isEqualToString:@"20"]) {
        //配置蓝牙定位mac数量
        operationID = mk_sm_taskConfigBlePositioningNumberOfMacOperation;
    }else if ([cmd isEqualToString:@"30"]) {
        //配置是否需要连接密码
        operationID = mk_sm_taskConfigNeedPasswordOperation;
    }else if ([cmd isEqualToString:@"31"]) {
        //配置连接密码
        operationID = mk_sm_taskConfigPasswordOperation;
    }else if ([cmd isEqualToString:@"32"]) {
        //配置蓝牙广播超时时间
        operationID = mk_sm_taskConfigBroadcastTimeoutOperation;
    }else if ([cmd isEqualToString:@"33"]) {
        //配置蓝牙TX Power
        operationID = mk_sm_taskConfigTxPowerOperation;
    }else if ([cmd isEqualToString:@"34"]) {
        //配置蓝牙广播名称
        operationID = mk_sm_taskConfigDeviceNameOperation;
    }else if ([cmd isEqualToString:@"35"]) {
        //配置蓝牙广播间隔
        operationID = mk_sm_taskConfigAdvIntervalOperation;
    }else if ([cmd isEqualToString:@"3a"]) {
        //无车校准
        operationID = mk_sm_taskNoParkingCalibrationOperation;
    }else if ([cmd isEqualToString:@"3d"]) {
        //读取触发停车检测次数
        operationID = mk_sm_taskReadParkingDetectionTimesOperation;
    }else if ([cmd isEqualToString:@"3f"]) {
        //配置停车检测灵敏度
        operationID = mk_sm_taskConfigParkingDetectionSensitivityOperation;
    }else if ([cmd isEqualToString:@"40"]) {
        //设置停车检测模式
        operationID = mk_sm_taskConfigParkingDetectionAlogorithmsOperation;
    }else if ([cmd isEqualToString:@"41"]) {
        //配置停车检测周期
        operationID = mk_sm_taskConfigParkingDetectionCycleOperation;
    }else if ([cmd isEqualToString:@"42"]) {
        //配置停车检测确认周期
        operationID = mk_sm_taskConfigParkingDetectionConfirmationDurationOperation;
    }else if ([cmd isEqualToString:@"43"]) {
        //配置停车检测阈值
        operationID = mk_sm_taskConfigParkingDetectionThresholdOperation;
    }else if ([cmd isEqualToString:@"44"]) {
        //设置车位类型
        operationID = mk_sm_taskConfigParkingSlotTypeOperation;
    }else if ([cmd isEqualToString:@"45"]) {
        //配置自校准功能开关
        operationID = mk_sm_taskConfigSelfCalibrationSwitchOperation;
    }else if ([cmd isEqualToString:@"46"]) {
        //配置自校准触发值
        operationID = mk_sm_taskConfigSelfCalibrationTriggerValueOperation;
    }else if ([cmd isEqualToString:@"47"]) {
        //配置自校准延时采样时间
        operationID = mk_sm_taskConfigSelfCalibrationDelayTimeOperation;
    }else if ([cmd isEqualToString:@"49"]) {
        //配置从机日志开关
        operationID = mk_sm_taskConfigParkingSystemLogsOperation;
    }else if ([cmd isEqualToString:@"51"]) {
        //配置rssi过滤规则
        operationID = mk_sm_taskConfigRssiFilterValueOperation;
    }else if ([cmd isEqualToString:@"52"]) {
        //配置广播内容过滤逻辑
        operationID = mk_sm_taskConfigFilterRelationshipOperation;
    }else if ([cmd isEqualToString:@"53"]) {
        //配置精准过滤MAC开关
        operationID = mk_sm_taskConfigFilterByMacPreciseMatchOperation;
    }else if ([cmd isEqualToString:@"54"]) {
        //配置反向过滤MAC开关
        operationID = mk_sm_taskConfigFilterByMacReverseFilterOperation;
    }else if ([cmd isEqualToString:@"55"]) {
        //配置MAC过滤规则
        operationID = mk_sm_taskConfigFilterMACAddressListOperation;
    }else if ([cmd isEqualToString:@"56"]) {
        //配置精准过滤Adv Name开关
        operationID = mk_sm_taskConfigFilterByAdvNamePreciseMatchOperation;
    }else if ([cmd isEqualToString:@"57"]) {
        //配置反向过滤Adv Name开关
        operationID = mk_sm_taskConfigFilterByAdvNameReverseFilterOperation;
    }else if ([cmd isEqualToString:@"5a"]) {
        //配置iBeacon类型过滤开关
        operationID = mk_sm_taskConfigFilterByBeaconStatusOperation;
    }else if ([cmd isEqualToString:@"5b"]) {
        //配置iBeacon类型过滤Major范围
        operationID = mk_sm_taskConfigFilterByBeaconMajorOperation;
    }else if ([cmd isEqualToString:@"5c"]) {
        //配置iBeacon类型过滤Minor范围
        operationID = mk_sm_taskConfigFilterByBeaconMinorOperation;
    }else if ([cmd isEqualToString:@"5d"]) {
        //配置iBeacon类型过滤UUID
        operationID = mk_sm_taskConfigFilterByBeaconUUIDOperation;
    }else if ([cmd isEqualToString:@"5e"]) {
        //配置UID类型过滤开关
        operationID = mk_sm_taskConfigFilterByUIDStatusOperation;
    }else if ([cmd isEqualToString:@"5f"]) {
        //配置UID类型过滤Namespace ID.
        operationID = mk_sm_taskConfigFilterByUIDNamespaceIDOperation;
    }else if ([cmd isEqualToString:@"60"]) {
        //配置UID类型过滤Instace ID.
        operationID = mk_sm_taskConfigFilterByUIDInstanceIDOperation;
    }else if ([cmd isEqualToString:@"61"]) {
        //配置URL类型过滤开关
        operationID = mk_sm_taskConfigFilterByURLStatusOperation;
    }else if ([cmd isEqualToString:@"62"]) {
        //配置URL类型过滤的内容
        operationID = mk_sm_taskConfigFilterByURLContentOperation;
    }else if ([cmd isEqualToString:@"63"]) {
        //配置TLM类型开关
        operationID = mk_sm_taskConfigFilterByTLMStatusOperation;
    }else if ([cmd isEqualToString:@"64"]) {
        //配置TLM过滤数据类型
        operationID = mk_sm_taskConfigFilterByTLMVersionOperation;
    }else if ([cmd isEqualToString:@"65"]) {
        //配置BXP-iBeacon类型过滤开关
        operationID = mk_sm_taskConfigFilterByBXPBeaconStatusOperation;
    }else if ([cmd isEqualToString:@"66"]) {
        //配置BXP-iBeacon类型过滤Major范围
        operationID = mk_sm_taskConfigFilterByBXPBeaconMajorOperation;
    }else if ([cmd isEqualToString:@"67"]) {
        //配置BXP-iBeacon类型过滤Minor范围
        operationID = mk_sm_taskConfigFilterByBXPBeaconMinorOperation;
    }else if ([cmd isEqualToString:@"68"]) {
        //配置BXP-iBeacon类型过滤UUID
        operationID = mk_sm_taskConfigFilterByBXPBeaconUUIDOperation;
    }else if ([cmd isEqualToString:@"69"]) {
        //配置BXP-DeviceInfo过滤开关
        operationID = mk_sm_taskConfigFilterByBXPDeviceInfoStatusOperation;
    }else if ([cmd isEqualToString:@"6a"]) {
        //配置BeaconX Pro-ACC设备过滤开关
        operationID = mk_sm_taskConfigBXPAccFilterStatusOperation;
    }else if ([cmd isEqualToString:@"6b"]) {
        //配置BeaconX Pro-TH设备过滤开关
        operationID = mk_sm_taskConfigBXPTHFilterStatusOperation;
    }else if ([cmd isEqualToString:@"6c"]) {
        //配置BXP-Button过滤开关
        operationID = mk_sm_taskConfigFilterByBXPButtonStatusOperation;
    }else if ([cmd isEqualToString:@"6d"]) {
        //配置BXP-Button类型过滤内容
        operationID = mk_sm_taskConfigFilterByBXPButtonAlarmStatusOperation;
    }else if ([cmd isEqualToString:@"6e"]) {
        //配置BXP-TagID类型过滤开关
        operationID = mk_sm_taskConfigFilterByBXPTagIDStatusOperation;
    }else if ([cmd isEqualToString:@"6f"]) {
        //配置BXP-TagID类型精准过滤Tag-ID开关
        operationID = mk_sm_taskConfigPreciseMatchTagIDStatusOperation;
    }else if ([cmd isEqualToString:@"70"]) {
        //配置BXP-TagID类型反向过滤Tag-ID开关
        operationID = mk_sm_taskConfigReverseFilterTagIDStatusOperation;
    }else if ([cmd isEqualToString:@"71"]) {
        //配置BXP-TagID过滤规则
        operationID = mk_sm_taskConfigFilterBXPTagIDListOperation;
    }else if ([cmd isEqualToString:@"72"]) {
        //配置PIR设备过滤开关
        operationID = mk_sm_taskConfigFilterByPirStatusOperation;
    }else if ([cmd isEqualToString:@"73"]) {
        //配置PIR设备过滤sensor_detection_status
        operationID = mk_sm_taskConfigFilterByPirDetectionStatusOperation;
    }else if ([cmd isEqualToString:@"74"]) {
        //配置PIR设备过滤sensor_sensitivity
        operationID = mk_sm_taskConfigFilterByPirSensorSensitivityOperation;
    }else if ([cmd isEqualToString:@"75"]) {
        //配置PIR设备过滤door_status
        operationID = mk_sm_taskConfigFilterByPirDoorStatusOperation;
    }else if ([cmd isEqualToString:@"76"]) {
        //配置PIR设备过滤delay_response_status
        operationID = mk_sm_taskConfigFilterByPirDelayResponseStatusOperation;
    }else if ([cmd isEqualToString:@"77"]) {
        //配置PIR设备Major过滤范围
        operationID = mk_sm_taskConfigFilterByPirMajorOperation;
    }else if ([cmd isEqualToString:@"78"]) {
        //配置PIR设备Minor过滤范围
        operationID = mk_sm_taskConfigFilterByPirMinorOperation;
    }else if ([cmd isEqualToString:@"79"]) {
        //配置Other过滤关系开关
        operationID = mk_sm_taskConfigFilterByOtherStatusOperation;
    }else if ([cmd isEqualToString:@"7a"]) {
        //配置Other过滤条件逻辑关系
        operationID = mk_sm_taskConfigFilterByOtherRelationshipOperation;
    }else if ([cmd isEqualToString:@"7b"]) {
        //配置Other过滤条件列表
        operationID = mk_sm_taskConfigFilterByOtherConditionsOperation;
    }else if ([cmd isEqualToString:@"91"]) {
        //配置LoRaWAN频段
        operationID = mk_sm_taskConfigRegionOperation;
    }else if ([cmd isEqualToString:@"92"]) {
        //配置LoRaWAN入网类型
        operationID = mk_sm_taskConfigModemOperation;
    }else if ([cmd isEqualToString:@"93"]) {
        //配置LoRaWAN DEVEUI
        operationID = mk_sm_taskConfigDEVEUIOperation;
    }else if ([cmd isEqualToString:@"94"]) {
        //配置LoRaWAN APPEUI
        operationID = mk_sm_taskConfigAPPEUIOperation;
    }else if ([cmd isEqualToString:@"95"]) {
        //配置LoRaWAN APPKEY
        operationID = mk_sm_taskConfigAPPKEYOperation;
    }else if ([cmd isEqualToString:@"96"]) {
        //配置LoRaWAN DEVADDR
        operationID = mk_sm_taskConfigDEVADDROperation;
    }else if ([cmd isEqualToString:@"97"]) {
        //配置LoRaWAN APPSKEY
        operationID = mk_sm_taskConfigAPPSKEYOperation;
    }else if ([cmd isEqualToString:@"98"]) {
        //配置LoRaWAN nwkSkey
        operationID = mk_sm_taskConfigNWKSKEYOperation;
    }else if ([cmd isEqualToString:@"99"]) {
        //配置LoRaWAN CH
        operationID = mk_sm_taskConfigCHValueOperation;
    }else if ([cmd isEqualToString:@"9a"]) {
        //配置LoRaWAN DR
        operationID = mk_sm_taskConfigDRValueOperation;
    }else if ([cmd isEqualToString:@"9b"]) {
        //配置LoRaWAN 数据发送策略
        operationID = mk_sm_taskConfigUplinkStrategyOperation;
    }else if ([cmd isEqualToString:@"9c"]) {
        //配置LoRaWAN duty cycle
        operationID = mk_sm_taskConfigDutyCycleStatusOperation;
    }else if ([cmd isEqualToString:@"9d"]) {
        //配置ADR_ACK_LIMIT
        operationID = mk_sm_taskConfigLorawanADRACKLimitOperation;
    }else if ([cmd isEqualToString:@"9e"]) {
        //配置ADR_ACK_DELAY
        operationID = mk_sm_taskConfigLorawanADRACKDelayOperation;
    }else if ([cmd isEqualToString:@"9f"]) {
        //配置LoRaWAN devtime指令同步间隔
        operationID = mk_sm_taskConfigTimeSyncIntervalOperation;
    }else if ([cmd isEqualToString:@"a0"]) {
        //配置LoRaWAN LinkCheckReq指令间隔
        operationID = mk_sm_taskConfigNetworkCheckIntervalOperation;
    }else if ([cmd isEqualToString:@"a1"]) {
        //配置心跳数据包上行参数
        operationID = mk_sm_taskConfigHeartbeatPayloadOperation;
    }else if ([cmd isEqualToString:@"a2"]) {
        //配置车位信息包上行
        operationID = mk_sm_taskConfigParkingInfoPayloadOperation;
    }else if ([cmd isEqualToString:@"a3"]) {
        //配置车位Beacon信息包上行参数
        operationID = mk_sm_taskConfigBeaconPayloadOperation;
    }else if ([cmd isEqualToString:@"a4"]) {
        //配置低电状态数据包上行参数
        operationID = mk_sm_taskConfigLowPowerPayloadOperation;
    }else if ([cmd isEqualToString:@"a5"]) {
        //配置关机信息包上行参数
        operationID = mk_sm_taskConfigShutDownPayloadOperation;
    }else if ([cmd isEqualToString:@"a6"]) {
        //配置事件信息包上行参数
        operationID = mk_sm_taskConfigEventPayloadOperation;
    }else if ([cmd isEqualToString:@"b0"]) {
        //触发从机固件升级
        operationID = mk_sm_taskSlaveStartUpdateOperation;
    }else if ([cmd isEqualToString:@"b1"]) {
        //从机固件数据包
        operationID = mk_sm_taskSendSlaveUpdateFileDataOperation;
    }
    
    return [self dataParserGetDataSuccess:@{@"success":@(success)} operationID:operationID];
}



#pragma mark -

+ (NSDictionary *)dataParserGetDataSuccess:(NSDictionary *)returnData operationID:(mk_sm_taskOperationID)operationID{
    if (!returnData) {
        return @{};
    }
    return @{@"returnData":returnData,@"operationID":@(operationID)};
}

@end
