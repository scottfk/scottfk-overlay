# 20261211 - Created by Claude (claude.ai, Anthropic) - scottfk
# cfg80211 API catch-up for os_dep/linux/ioctl_cfg80211.c (run with perl -0p);
# moved out of rtl8188gu-9999.ebuild to keep its lines under 120 chars.
s/cfg80211_ch_switch_notify\(adapter->pnetdev, &chdef, 0, 0\)/cfg80211_ch_switch_notify(adapter->pnetdev, &chdef, 0)/g;
s/(cfg80211_rtw_set_wiphy_params\(struct wiphy \*wiphy, )(u32 changed\))/${1}int radio_idx, $2/g;
s/(cfg80211_rtw_set_txpower\(struct wiphy \*wiphy,.*?\t)(enum nl80211_tx_power_setting)/${1}int radio_idx,\n\t$2/s;
s/(cfg80211_rtw_get_txpower\(struct wiphy \*wiphy,.*?)(int \*dbm\))/${1}int radio_idx,\n\tunsigned int link_id,\n\t$2/s;
s/(cfg80211_rtw_set_monitor_channel\(struct wiphy \*wiphy.*?)(\t, struct cfg80211_chan_def \*chandef)/$1\t, struct net_device *dev\n$2/s;
