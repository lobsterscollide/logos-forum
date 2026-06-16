#pragma once

#include "rep_forum_source.h"
#include "logos_ui_plugin_context.h"

class ForumBackend : public ForumSimpleSource,
                     public LogosUiPluginContext
{
public:
    void publishPost(const QString &topic, const QString &content) override;
    void subscribeTopic(const QString &topic) override;
    void unsubscribeTopic(const QString &topic) override;

private:
    void appendPost(const QString &topic, const QString &content, const QString &sender);
};
