#include "forum_backend.h"

// Stub backend — IPC interface is defined; real delivery goes through
// a Forum Comms module that wraps logos-delivery (not yet implemented).
// This backend simulates local-only post delivery so the UI is testable
// in Basecamp without a network peer.

void ForumBackend::publishPost(const QString &topic, const QString &content)
{
    // TODO: forward to Forum Comms module via logos-delivery
    appendPost(topic, content, identity());
}

void ForumBackend::subscribeTopic(const QString &topic)
{
    if (subscribedTopics().contains(topic))
        return;

    QStringList topics = subscribedTopics();
    topics.append(topic);
    setSubscribedTopics(topics);
    setStatus(QStringLiteral("Subscribed to %1").arg(topic));
}

void ForumBackend::unsubscribeTopic(const QString &topic)
{
    QStringList topics = subscribedTopics();
    topics.removeAll(topic);
    setSubscribedTopics(topics);
    setStatus(QStringLiteral("Unsubscribed from %1").arg(topic));
}

void ForumBackend::appendPost(const QString &topic, const QString &content, const QString &sender)
{
    QVariantMap post;
    post[QStringLiteral("topic")]   = topic;
    post[QStringLiteral("content")] = content;
    post[QStringLiteral("sender")]  = sender.isEmpty() ? QStringLiteral("anonymous") : sender;

    QVariantList current = posts();
    current.prepend(post);
    // Keep at most 200 posts in memory (ephemeral V1 — no storage layer yet)
    if (current.size() > 200)
        current.resize(200);
    setPosts(current);
    setStatus(QStringLiteral("New post in %1").arg(topic));
}
