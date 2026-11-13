//
//  MKSMFilterByRawDataProtocol.h
//  MKLoRaWAN-SM
//
//  Created by aa on 2026/11/13.
//

#import "MKFilterByRawDataProtocol.h"

NS_ASSUME_NONNULL_BEGIN

/// SM 模块 FilterByRawData 页面 Protocol，继承基础库 MKFilterByRawDataProtocol。
/// SM 硬件特有的扩展可以在这里追加。
@protocol MKSMFilterByRawDataProtocol <MKFilterByRawDataProtocol>

@end

NS_ASSUME_NONNULL_END
