//
//  MKSMSlaveUpdateModel.h
//  MKLoRaWAN-SM_Example
//
//  Created by aa on 2024/6/17.
//  Copyright © 2024 lovexiaoxia. All rights reserved.
//

#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

@interface MKSMSlaveUpdateModel : NSObject

- (void)updateWithFileUrl:(NSString *)url
                 sucBlock:(void (^)(void))sucBlock
              failedBlock:(void (^)(NSError *error))failedBlock;

@end

NS_ASSUME_NONNULL_END
