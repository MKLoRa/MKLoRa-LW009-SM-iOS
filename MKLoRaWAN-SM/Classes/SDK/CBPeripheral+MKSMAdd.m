//
//  CBPeripheral+MKSMAdd.m
//  MKLoRaWAN-SM_Example
//
//  Created by aa on 2024/6/7.
//  Copyright © 2024 aadyx2007@163.com. All rights reserved.
//

#import "CBPeripheral+MKSMAdd.h"

#import <objc/runtime.h>

static const char *sm_manufacturerKey = "sm_manufacturerKey";
static const char *sm_deviceModelKey = "sm_deviceModelKey";
static const char *sm_hardwareKey = "sm_hardwareKey";
static const char *sm_softwareKey = "sm_softwareKey";
static const char *sm_firmwareKey = "sm_firmwareKey";

static const char *sm_passwordKey = "sm_passwordKey";
static const char *sm_disconnectTypeKey = "sm_disconnectTypeKey";
static const char *sm_customKey = "sm_customKey";
static const char *sm_logKey = "sm_logKey";
static const char *sm_slaveKey = "sm_slaveKey";

static const char *sm_passwordNotifySuccessKey = "sm_passwordNotifySuccessKey";
static const char *sm_disconnectTypeNotifySuccessKey = "sm_disconnectTypeNotifySuccessKey";
static const char *sm_customNotifySuccessKey = "sm_customNotifySuccessKey";

@implementation CBPeripheral (MKSMAdd)

- (void)sm_updateCharacterWithService:(CBService *)service {
    NSArray *characteristicList = service.characteristics;
    if ([service.UUID isEqual:[CBUUID UUIDWithString:@"180A"]]) {
        //设备信息
        for (CBCharacteristic *characteristic in characteristicList) {
            if ([characteristic.UUID isEqual:[CBUUID UUIDWithString:@"2A24"]]) {
                objc_setAssociatedObject(self, &sm_deviceModelKey, characteristic, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
            }else if ([characteristic.UUID isEqual:[CBUUID UUIDWithString:@"2A26"]]) {
                objc_setAssociatedObject(self, &sm_firmwareKey, characteristic, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
            }else if ([characteristic.UUID isEqual:[CBUUID UUIDWithString:@"2A27"]]) {
                objc_setAssociatedObject(self, &sm_hardwareKey, characteristic, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
            }else if ([characteristic.UUID isEqual:[CBUUID UUIDWithString:@"2A28"]]) {
                objc_setAssociatedObject(self, &sm_softwareKey, characteristic, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
            }else if ([characteristic.UUID isEqual:[CBUUID UUIDWithString:@"2A29"]]) {
                objc_setAssociatedObject(self, &sm_manufacturerKey, characteristic, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
            }
        }
        return;
    }
    if ([service.UUID isEqual:[CBUUID UUIDWithString:@"AA00"]]) {
        //自定义
        for (CBCharacteristic *characteristic in characteristicList) {
            if ([characteristic.UUID isEqual:[CBUUID UUIDWithString:@"AA00"]]) {
                objc_setAssociatedObject(self, &sm_passwordKey, characteristic, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
                [self setNotifyValue:YES forCharacteristic:characteristic];
            }else if ([characteristic.UUID isEqual:[CBUUID UUIDWithString:@"AA01"]]) {
                objc_setAssociatedObject(self, &sm_disconnectTypeKey, characteristic, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
                [self setNotifyValue:YES forCharacteristic:characteristic];
            }else if ([characteristic.UUID isEqual:[CBUUID UUIDWithString:@"AA02"]]) {
                objc_setAssociatedObject(self, &sm_customKey, characteristic, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
                [self setNotifyValue:YES forCharacteristic:characteristic];
            }else if ([characteristic.UUID isEqual:[CBUUID UUIDWithString:@"AA04"]]) {
                objc_setAssociatedObject(self, &sm_logKey, characteristic, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
            }else if ([characteristic.UUID isEqual:[CBUUID UUIDWithString:@"AA06"]]) {
                objc_setAssociatedObject(self, &sm_slaveKey, characteristic, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
                [self setNotifyValue:YES forCharacteristic:characteristic];
            }
        }
        return;
    }
}

- (void)sm_updateCurrentNotifySuccess:(CBCharacteristic *)characteristic {
    if ([characteristic.UUID isEqual:[CBUUID UUIDWithString:@"AA00"]]) {
        objc_setAssociatedObject(self, &sm_passwordNotifySuccessKey, @(YES), OBJC_ASSOCIATION_RETAIN_NONATOMIC);
        return;
    }
    if ([characteristic.UUID isEqual:[CBUUID UUIDWithString:@"AA01"]]) {
        objc_setAssociatedObject(self, &sm_disconnectTypeNotifySuccessKey, @(YES), OBJC_ASSOCIATION_RETAIN_NONATOMIC);
        return;
    }
    if ([characteristic.UUID isEqual:[CBUUID UUIDWithString:@"AA02"]]) {
        objc_setAssociatedObject(self, &sm_customNotifySuccessKey, @(YES), OBJC_ASSOCIATION_RETAIN_NONATOMIC);
        return;
    }
}

- (BOOL)sm_connectSuccess {
    if (![objc_getAssociatedObject(self, &sm_customNotifySuccessKey) boolValue] || ![objc_getAssociatedObject(self, &sm_passwordNotifySuccessKey) boolValue] || ![objc_getAssociatedObject(self, &sm_disconnectTypeNotifySuccessKey) boolValue]) {
        return NO;
    }
    if (!self.sm_manufacturer || !self.sm_deviceModel || !self.sm_hardware || !self.sm_software || !self.sm_firmware) {
        return NO;
    }
    if (!self.sm_password || !self.sm_disconnectType || !self.sm_custom || !self.sm_log || !self.sm_slave) {
        return NO;
    }
    return YES;
}

- (void)sm_setNil {
    objc_setAssociatedObject(self, &sm_manufacturerKey, nil, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
    objc_setAssociatedObject(self, &sm_deviceModelKey, nil, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
    objc_setAssociatedObject(self, &sm_hardwareKey, nil, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
    objc_setAssociatedObject(self, &sm_softwareKey, nil, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
    objc_setAssociatedObject(self, &sm_firmwareKey, nil, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
    
    objc_setAssociatedObject(self, &sm_passwordKey, nil, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
    objc_setAssociatedObject(self, &sm_disconnectTypeKey, nil, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
    objc_setAssociatedObject(self, &sm_customKey, nil, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
    objc_setAssociatedObject(self, &sm_logKey, nil, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
    objc_setAssociatedObject(self, &sm_slaveKey, nil, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
    
    objc_setAssociatedObject(self, &sm_passwordNotifySuccessKey, nil, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
    objc_setAssociatedObject(self, &sm_disconnectTypeNotifySuccessKey, nil, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
    objc_setAssociatedObject(self, &sm_customNotifySuccessKey, nil, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
}

#pragma mark - getter

- (CBCharacteristic *)sm_manufacturer {
    return objc_getAssociatedObject(self, &sm_manufacturerKey);
}

- (CBCharacteristic *)sm_deviceModel {
    return objc_getAssociatedObject(self, &sm_deviceModelKey);
}

- (CBCharacteristic *)sm_hardware {
    return objc_getAssociatedObject(self, &sm_hardwareKey);
}

- (CBCharacteristic *)sm_software {
    return objc_getAssociatedObject(self, &sm_softwareKey);
}

- (CBCharacteristic *)sm_firmware {
    return objc_getAssociatedObject(self, &sm_firmwareKey);
}

- (CBCharacteristic *)sm_password {
    return objc_getAssociatedObject(self, &sm_passwordKey);
}

- (CBCharacteristic *)sm_disconnectType {
    return objc_getAssociatedObject(self, &sm_disconnectTypeKey);
}

- (CBCharacteristic *)sm_custom {
    return objc_getAssociatedObject(self, &sm_customKey);
}

- (CBCharacteristic *)sm_log {
    return objc_getAssociatedObject(self, &sm_logKey);
}

- (CBCharacteristic *)sm_slave {
    return objc_getAssociatedObject(self, &sm_slaveKey);
}

@end
