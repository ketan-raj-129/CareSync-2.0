package com.caresync.model;

import java.io.Serializable;

/**
 * SystemSetting represents hospital config parameters.
 */
public class SystemSetting implements Serializable {
    private static final long serialVersionUID = 1L;

    private int settingId;
    private String settingKey;
    private String settingValue;

    public SystemSetting() {
    }

    public SystemSetting(int settingId, String settingKey, String settingValue) {
        this.settingId = settingId;
        this.settingKey = settingKey;
        this.settingValue = settingValue;
    }

    public int getSettingId() {
        return settingId;
    }

    public void setSettingId(int settingId) {
        this.settingId = settingId;
    }

    public String getSettingKey() {
        return settingKey;
    }

    public void setSettingKey(String settingKey) {
        this.settingKey = settingKey;
    }

    public String getSettingValue() {
        return settingValue;
    }

    public void setSettingValue(String settingValue) {
        this.settingValue = settingValue;
    }
}
