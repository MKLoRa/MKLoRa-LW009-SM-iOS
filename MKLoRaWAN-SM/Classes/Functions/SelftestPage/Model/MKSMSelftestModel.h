//
//  MKSMSelftestModel.h
//  MKLoRaWAN-SM_Example
//
//  Created by aa on 2024/6/7.
//  Copyright © 2024 aadyx2007@163.com. All rights reserved.
//

#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

@interface MKSMSelftestModel : NSObject

@property (nonatomic, copy)NSString *htStatus;

@property (nonatomic, copy)NSString *slave;

@property (nonatomic, copy)NSString *pcbaStatus;

@property (nonatomic, assign)BOOL calibrationStatus;

@property (nonatomic, copy)NSString *fwVersion;

@property (nonatomic, copy)NSString *hwVersion;

@property (nonatomic, copy)NSString *proticolVersion;

@property (nonatomic, assign)BOOL logIsOn;

- (void)readDataWithSucBlock:(void (^)(void))sucBlock failedBlock:(void (^)(NSError *error))failedBlock;;

@end

NS_ASSUME_NONNULL_END
