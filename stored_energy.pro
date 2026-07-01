QT       += core gui sql charts serialport serialbus network svg

greaterThan(QT_MAJOR_VERSION, 4): QT += widgets

CONFIG += c++17

# The following define makes your compiler emit warnings if you use
# any Qt feature that has been marked deprecated (the exact warnings
# depend on your compiler). Please consult the documentation of the
# deprecated API in order to know how to port your code away from it.
DEFINES += QT_DEPRECATED_WARNINGS

# You can also make your code fail to compile if it uses deprecated APIs.
# In order to do so, uncomment the following line.
# You can also select to disable deprecated APIs only up to a certain version of Qt.
#DEFINES += QT_DISABLE_DEPRECATED_BEFORE=0x060000    # disables all the APIs deprecated before Qt 6.0.0

# Include paths for modular structure
INCLUDEPATH += \
    src \
    src/core \
    src/algorithms \
    src/communication \
    src/communication/protocols \
    src/communication/transport \
    src/communication/dataparser \
    src/device \
    src/ui \
    src/serial_port_api \
    src/serial_port_api/third_party

# Core module
SOURCES += \
    src/algorithms/voltagequalityalgorithm.cpp \
    src/main.cpp \
    src/core/configmanager.cpp \
    src/core/datamanager.cpp \
    src/core/databasemanager.cpp \
    src/core/dataeventbus.cpp \
    src/core/commandbus.cpp \
    src/core/commandworker.cpp \
    src/core/pcscommandhandler.cpp \
    src/core/customcommandhandler.cpp \
    src/core/modbuscommandhandler.cpp \
    src/core/logger.cpp \
    src/core/errorcodes.cpp \
    src/core/errorhandler.cpp \
    src/core/usermanager.cpp \
    src/core/voltageregulationcontroller.cpp \
    src/ui/commandrequesthandler.cpp

HEADERS += \
    src/algorithms/voltagequalityalgorithm.h \
    src/algorithms/voltagequalitydemo.h \
    src/core/voltageregulationcontroller.h \
    src/core/configmanager.h \
    src/core/datamanager.h \
    src/core/databasemanager.h \
    src/core/dataeventbus.h \
    src/core/commandbus.h \
    src/core/commandworker.h \
    src/core/icommandhandler.h \
    src/core/pcscommandhandler.h \
    src/core/customcommandhandler.h \
    src/core/modbuscommandhandler.h \
    src/core/logger.h \
    src/core/errorcodes.h \
    src/core/errorhandler.h \
    src/core/usermanager.h \
    src/ui/commandrequesthandler.h

# Communication module
SOURCES += \
    src/communication/abstractcommunication.cpp \
    src/communication/communicationmanager.cpp \
    src/communication/modbus_utils.cpp \
    src/communication/framecodec.cpp \
    src/communication/protocolrouter.cpp

HEADERS += \
    src/communication/abstractcommunication.h \
    src/communication/communicationmanager.h \
    src/communication/communication_types.h \
    src/communication/modbus_utils.h \
    src/communication/framecodec.h \
    src/communication/frame_config.h \
    src/communication/protocolrouter.h

# Communication protocols
SOURCES += \
    src/communication/protocols/modbustcpclient.cpp \
    src/communication/protocols/modbusrtuclient.cpp \
    src/communication/protocols/rs232serialport.cpp \
    src/communication/protocols/serialserverclient.cpp \
    src/communication/protocols/serialserverserver.cpp \
    src/communication/protocols/pcsprotohandler.cpp \
    src/communication/protocols/customprotohandler.cpp

HEADERS += \
    src/communication/protocols/modbustcpclient.h \
    src/communication/protocols/modbusrtuclient.h \
    src/communication/protocols/rs232serialport.h \
    src/communication/protocols/serialserverclient.h \
    src/communication/protocols/serialserverserver.h \
    src/communication/protocols/iprotohandler.h \
    src/communication/protocols/pcsprotohandler.h \
    src/communication/protocols/customprotohandler.h

# Communication transport layer
SOURCES += \
    src/communication/transport/tcpservertransport.cpp

HEADERS += \
    src/communication/transport/itransport.h \
    src/communication/transport/tcpservertransport.h

# Communication data parser layer
SOURCES += \
    src/communication/dataparser/dataparsermanager.cpp \
    src/communication/dataparser/pcsdataparser.cpp \
    src/communication/dataparser/modbusdataparser.cpp \
    src/communication/dataparser/customdataparser.cpp

HEADERS += \
    src/communication/dataparser/idataparser.h \
    src/communication/dataparser/dataparsermanager.h \
    src/communication/dataparser/pcsdataparser.h \
    src/communication/dataparser/modbusdataparser.h \
    src/communication/dataparser/customdataparser.h

# UI module
SOURCES += \
    src/ui/mainwindow.cpp \
    src/ui/sidebar.cpp \
    src/ui/chartwidget.cpp \
    src/ui/historydialog.cpp \
    src/ui/thememanager.cpp \
    src/ui/calendarpopup.cpp \
    src/ui/datepicker.cpp \
    src/ui/statusbar.cpp \
    src/ui/navigationbar.cpp \
    src/ui/settingspage.cpp \
    src/ui/historydatapage.cpp \
    src/ui/devicedetectioncard.cpp \
    src/ui/cardwidget.cpp \
    src/ui/metricitem.cpp \
    src/ui/commandresponsehandler.cpp \
    src/ui/pcsparameterdialog.cpp \
    src/ui/realtimedatapage.cpp \
    src/ui/metadatapage.cpp \
    src/ui/login_dialog.cpp \
    src/ui/collapsiblepanel.cpp \
    src/ui/collectorinfopanel.cpp

HEADERS += \
    src/ui/mainwindow.h \
    src/ui/sidebar.h \
    src/ui/chartwidget.h \
    src/ui/historydialog.h \
    src/ui/thememanager.h \
    src/ui/calendarpopup.h \
    src/ui/datepicker.h \
    src/ui/uitypes.h \
    src/ui/designtokens.h \
    src/ui/statusbar.h \
    src/ui/navigationbar.h \
    src/ui/settingspage.h \
    src/ui/historydatapage.h \
    src/ui/devicedetectioncard.h \
    src/ui/cardwidget.h \
    src/ui/metricitem.h \
    src/ui/slidetoggle.h \
    src/ui/commandresponsehandler.h \
    src/ui/pcsparameterdialog.h \
    src/ui/realtimedatapage.h \
    src/ui/metadatapage.h \
    src/ui/login_dialog.h \
    src/ui/collapsiblepanel.h \
    src/ui/collectorinfopanel.h

FORMS += \
    src/ui/mainwindow.ui

# Device module
SOURCES += \
    src/device/devicemanager.cpp \
    src/device/abstractpollingfactory.cpp \
    src/device/modbusdeviceadapter.cpp \
    src/device/pcsdeviceadapter.cpp \
    src/device/pcsadapterfactory.cpp \
    src/device/customdeviceadapter.cpp \
    src/device/customadapterfactory.cpp

HEADERS += \
    src/device/device_types.h \
    src/device/ideviceadapter.h \
    src/device/devicemanager.h \
    src/device/modbusdeviceadapter.h \
    src/device/pcsdeviceadapter.h \
    src/device/pcsadapterfactory.h \
    src/device/customdeviceadapter.h \
    src/device/customadapterfactory.h

# Default rules for deployment.
qnx: target.path = /tmp/$${TARGET}/bin
else: unix:!android: target.path = /opt/$${TARGET}/bin
!isEmpty(target.path): INSTALLS += target

# Serial Server API 源文件（直接编译而非链接库）
SOURCES += \
    src/serial_port_api/interface/interface_api.cpp \
    src/serial_port_api/interface/callback_mgr.cpp \
    src/serial_port_api/interface/json_wrapper.cpp \
    src/serial_port_api/core/connection.cpp \
    src/serial_port_api/core/socket_pool.cpp \
    src/serial_port_api/core/data_cache.cpp \
    src/serial_port_api/core/server_connection.cpp \
    src/serial_port_api/core/server_listener.cpp

HEADERS += \
    src/serial_port_api/interface/interface_api.h \
    src/serial_port_api/interface/callback_mgr.h \
    src/serial_port_api/interface/json_wrapper.h \
    src/serial_port_api/core/connection.h \
    src/serial_port_api/core/socket_pool.h \
    src/serial_port_api/core/data_cache.h \
    src/serial_port_api/core/server_connection.h \
    src/serial_port_api/core/server_listener.h \
    src/serial_port_api/common/types.h \
    src/serial_port_api/common/constants.h

RESOURCES += resources.qrc

# Windows 需要链接 ws2_32
win32: LIBS += -lws2_32

# 测试配置（可选启用）
CONFIG(test) {
    QT += testlib
    DEFINES += ENABLE_TESTS
    SOURCES += tests/test_main.cpp
}