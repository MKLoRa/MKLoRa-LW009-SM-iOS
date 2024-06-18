//
//  MKSMParkSettingsPageModel.h
//  MKLoRaWAN-SM_Example
//
//  Created by aa on 2024/6/7.
//  Copyright © 2024 aadyx2007@163.com. All rights reserved.
//

#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

@interface MKSMParkSettingsPageModel : NSObject

/// 0:Magnetic Sensor Only  1:Radar Only  2:Joint Detection(Magnetic&Radar)
@property (nonatomic, assign)NSInteger alogorithms;

@property (nonatomic, assign)NSInteger sensitivity;

@property (nonatomic, copy)NSString *cycle;

@property (nonatomic, copy)NSString *duration;

/// 0:OFF  1:ON
@property (nonatomic, assign)NSInteger bleReportSwitch;

/// 0:OFF  1:ON
@property (nonatomic, assign)NSInteger independentDataReport;

- (void)readDataWithSucBlock:(void (^)(void))sucBlock failedBlock:(void (^)(NSError *error))failedBlock;

- (void)configDataWithSucBlock:(void (^)(void))sucBlock failedBlock:(void (^)(NSError *error))failedBlock;

@end

NS_ASSUME_NONNULL_END
