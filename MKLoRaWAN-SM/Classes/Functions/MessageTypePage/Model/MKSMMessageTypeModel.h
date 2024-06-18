//
//  MKSMMessageTypeModel.h
//  MKLoRaWAN-SM_Example
//
//  Created by aa on 2024/6/7.
//  Copyright © 2024 aadyx2007@163.com. All rights reserved.
//

#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

@interface MKSMMessageTypeModel : NSObject

@property (nonatomic, assign)NSInteger heartbeatType;

@property (nonatomic, assign)NSInteger heartbeatMaxTimes;

@property (nonatomic, assign)NSInteger parkPayloadType;

@property (nonatomic, assign)NSInteger parkPayloadMaxTimes;

@property (nonatomic, assign)NSInteger beaconType;

@property (nonatomic, assign)NSInteger beaconMaxTimes;

@property (nonatomic, assign)NSInteger lowpowerType;

@property (nonatomic, assign)NSInteger lowpowerMaxTimes;

@property (nonatomic, assign)NSInteger shutDownType;

@property (nonatomic, assign)NSInteger shutDownMaxTimes;

@property (nonatomic, assign)NSInteger eventType;

@property (nonatomic, assign)NSInteger eventMaxTimes;


- (void)readDataWithSucBlock:(void (^)(void))sucBlock failedBlock:(void (^)(NSError *error))failedBlock;

- (void)configDataWithSucBlock:(void (^)(void))sucBlock failedBlock:(void (^)(NSError *error))failedBlock;

@end

NS_ASSUME_NONNULL_END
